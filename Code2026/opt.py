from simulate import *
from powermodel import *
from theme import *
import numpy as np
import polars as pl
from scipy.optimize import minimize
from scipy.optimize import NonlinearConstraint
import plotly.graph_objects as go
from plotly.subplots import make_subplots

# 设置随机种子，保证结果可复现
np.random.seed(7)

class BatteryModel:
    def __init__(self, capacity_mah=3300):
        # 电池参数
        self.capacity_ah = capacity_mah / 1000
        # 总能量 
        self.capacity_j = self.capacity_ah * self.v() * 3600

    def v(self):
        return 3.75

# ==========================================
# 仿真参数设定 (Configuration)
# ==========================================
pg = SimulateReality(4)
power = PowerModel()
battery = BatteryModel()

T_hours = 4                 # 仿真总时长：4小时
DT = 600           # 时间步长（秒）
N = int(T_hours * 3600 / DT) # 总的时间步数 (N=16)

# 电池与SOC (State of Charge) 参数
SOC0 = 1.00                 # 初始电量 100%
SOC_min = 0.10              # 终端电量硬约束：不能低于 20%
E_nom_Wh = 14.5             # 电池标称容量 (瓦时)，此处设定的值是为了让满足SOC_min约束具有挑战性但可行
E_nom_J = E_nom_Wh * 3600.0 # 转换为焦耳 (J)
eta = 0.95                  # 电池放电效率

# 控制变量范围
# c: 连接性系数 (Connectivity), 0.3=低数据模式, 1.0=全同步
# r: 刷新率系数 (Refresh Rate), 0.2=低刷, 1.0=高刷
c_min, c_max = 0.30, 1.00
r_min, r_max = 0.20, 1.00
f_min, f_max = 60.0, 120.0  # 刷新率对应的物理含义 (60Hz - 120Hz)

# 功率模型参数 (Power Model Parameters)
# 单位均为瓦特 (W)
P_idle = 0.50               # 待机基础功耗
P_other = 0.60              # 其他组件功耗 (CPU/GPU等)
# 射频(Radio)功耗范围：信号越差，为了维持连接，功率越高
P_radio_low, P_radio_high = 0.45, 1.75
# 屏幕(Display)功耗范围：环境光越强或内容越亮，功率越高
P_disp_low, P_disp_high = 0.65, 1.70

# 节能系数：降低 c 或 r 能节省的最大比例
beta_net_max = 0.30         # 降低连接性最多节省 30% 射频功耗
beta_disp_max = 0.48        # 降低刷新率最多节省 48% 屏幕功耗

# 优化目标中的平滑项权重 (防止控制策略剧烈抖动)
lambda_c, lambda_r = 0.15, 0.12

# ==========================================
# 环境干扰生成 (Disturbances Generation)
# ==========================================
# 模拟现实世界中随时间变化的外部环境
k = np.arange(N)
t_hr = k * DT / 3600.0      # 时间轴 (小时)
sigmoid = lambda x: 1/(1+np.exp(-x))

# d_net: 网络环境干扰 (0=信号极好, 1=信号极差)
# 包含正弦波动和随机噪声
d_net = 0.55 + 0.25*np.sin(2*np.pi*(t_hr/1.8)) + 0.08*np.random.randn(N)
d_net = np.clip(d_net, 0, 1)

# d_mob: 用户移动性干扰 (0=静止, 1=高速移动)
# 移动越快，维持高质量网络体验越难
d_mob = 0.40 + 0.35*sigmoid(3*(np.sin(2*np.pi*(t_hr/2.2))-0.2)) + 0.06*np.random.randn(N)
d_mob = np.clip(d_mob, 0, 1)

# d_motion: 设备运动干扰 (0=平稳, 1=剧烈晃动)
# 影响屏幕功耗或观看体验
d_motion = 0.50 + 0.30*np.sin(2*np.pi*(t_hr/1.2 + 0.1)) + 0.07*np.random.randn(N)
d_motion = np.clip(d_motion, 0, 1)

# 保存场景数据以供分析
scenario = pl.DataFrame({"step": k, "t_hr": t_hr, "d_net": d_net, "d_mob": d_mob, "d_motion": d_motion})

# ==========================================
# 辅助函数与物理模型 (Helpers & Physics)
# ==========================================

def refresh_hz(r):
    """将归一化控制变量 r 映射到实际赫兹数"""
    return f_min + (f_max - f_min) * r

def weakening_net(c):
    """计算因降低连接性(c)带来的功耗削减比例"""
    # c越小(1-c越大)，削减比例越高，但这受限于 beta_net_max
    return np.clip(beta_net_max * (1 - c), 0.0, beta_net_max)

def weakening_disp(r):
    """计算因降低刷新率(r)带来的功耗削减比例"""
    return np.clip(beta_disp_max * (1 - r), 0.0, beta_disp_max)

def P_radio_base(d):
    """根据网络干扰(信号质量)计算射频基准功耗"""
    return P_radio_low + (P_radio_high - P_radio_low) * d

def P_disp_base(d):
    """根据运动干扰(或环境光)计算屏幕基准功耗"""
    return P_disp_low + (P_disp_high - P_disp_low) * d

def total_power(c, r):
    """
    计算总功率 P_total
    输入: c (数组), r (数组)
    输出: 包含各分量功率的字典
    """
    # 1. 计算受环境影响的基准功耗
    Pr0 = P_radio_base(d_net)
    Pd0 = P_disp_base(d_motion)
    
    # 2. 根据控制变量 c, r 计算实际节省后的功耗
    # 公式: 实际功率 = 基准功率 * (1 - 节能比例)
    Pr = Pr0 * (1 - weakening_net(c))
    Pd = Pd0 * (1 - weakening_disp(r))
    
    # 3. 总功率 = 待机 + 其他 + 射频 + 屏幕
    Ptot = P_idle + P_other + Pr + Pd
    return {"P_total": Ptot, "P_idle": np.full_like(Ptot, P_idle), "P_other": np.full_like(Ptot, P_other),
            "P_radio": Pr, "P_disp": Pd}

def p_total(power: PowerModel):
    # 获取当前时间各组件功耗
    P_screen = power.screen_power(1, 0.6, 0.7)
    P_wifi = power.wifi_power(1, 9)
    P_lte = power.lte_power(pg.t_step, 1, 8, 1)
    P_gps = power.gps_power(1)
    P_audio = power.audio_power(1)
    P_cpu = power.cpu_power(0.7)
    P_back = power.back_power(5)
    P_total = P_screen + P_wifi + P_lte + P_gps + P_audio + P_cpu + P_back
    return P_total, P_screen, P_wifi, P_lte, P_gps, P_audio, P_cpu, P_back


def q_net(c, a=2.2):
    """
    网络体验质量模型 (Quality of Network Experience)
    输入: c (连接性)
    逻辑:
    - 基础收益: 1 - exp(-a*c) (边际收益递减)
    - 上下文因子: 信号越差(d_net大)，c的作用越明显(或此时更需要c)
    - 移动惩罚: 移动越快(d_mob大)，如果c不足，体验下降得越厉害
    """
    benefit = 1 - np.exp(-a * c)
    context = 0.65 + 0.35 * d_net
    mobility_penalty = 1 - 0.30 * d_mob * (1 - c)
    return benefit
    # return np.clip(benefit * context * mobility_penalty, 0, 1)

def q_rr(r):
    """
    刷新率体验质量模型
    简单线性映射: r=1 -> 1.0 (最佳), r=0 -> 0.0
    """
    return np.clip((refresh_hz(r) - f_min) / (f_max - f_min), 0, 1)

def simulate_soc(c, r):
    """
    前向仿真函数：给定控制序列 c 和 r，计算 SOC 轨迹
    """
    comps = total_power(c, r)
    Ptot = comps["P_total"]
    soc = np.zeros(N + 1)
    soc[0] = SOC0
    E = SOC0 * E_nom_J # 初始能量(焦耳)
    
    for i in range(N):
        # 能量积分: E_new = E_old - (Power * time / efficiency)
        E -= (Ptot[i] * DT) / eta
        soc[i+1] = max(E / E_nom_J, 0.0) # 归一化为 0~1
        
    return soc, comps

# ==========================================
# 基准与可行性分析 (Baseline & Feasibility)
# ==========================================

# 场景A: 全功率跑 (Baseline)
# c=1.0, r=1.0，完全不考虑省电
cb = np.ones(N)
rb = np.ones(N)
soc_b, comps_b = simulate_soc(cb, rb)
Pavg_b = float(np.mean(comps_b["P_total"]))
print(f"Baseline: P_avg={Pavg_b:.3f} W, SOC_end={soc_b[-1]:.4f}")
# 注意：如果 SOC_end < SOC_min，说明不优化直接跑是不行的

# 场景B: 最小功率跑 (Min-controls)
# 检查即使全开省电模式，是否能满足电量约束
cmin_arr = np.full(N, c_min)
rmin_arr = np.full(N, r_min)
soc_min_ctrl, comps_min_ctrl = simulate_soc(cmin_arr, rmin_arr)
print(f"Min-controls: P_avg={float(np.mean(comps_min_ctrl['P_total'])):.3f} W, SOC_end={soc_min_ctrl[-1]:.4f}")

# ==========================================
# 优化求解 (Optimization Setup)
# ==========================================

# 优化辅助参数
kappa = 25.0
# Softplus: 光滑的 ReLU 近似函数，用于在目标函数中惩罚质量不足
# 当 x>0 时接近线性，当 x<0 时接近 0，但在 0 处可导
softplus = lambda x: np.log1p(np.exp(kappa*x))/kappa

qnet_pref, qrr_pref = 1.0, 1.0  # 用户期望的完美质量
alpha_power = 0.05              # 功耗在目标函数中的权重

def objective(x):
    """
    目标函数 J(x)
    x: 长度为 2N 的一维数组，前 N 个是 c，后 N 个是 r
    """
    c = x[:N]
    r = x[N:]
    
    # 1. 计算当前的质量指标
    qn = q_net(c)
    qr = q_rr(r)

    # 2. 计算质量亏损 (Deficit)
    # 只有当质量低于 pref 时才会有较大的惩罚值 (类似 ReLU 逻辑)
    d_net_def = softplus((qnet_pref - qn)/qnet_pref)
    d_rr_def = softplus((qrr_pref - qr)/qrr_pref)

    # 3. 计算控制变量的抖动 (平滑项)
    # 我们不希望手机每15分钟就剧烈切换模式
    dc = np.diff(c, prepend=c[0])
    dr = np.diff(r, prepend=r[0])

    # 4. 构建总代价 J
    # Term 1: 体验质量损失 (平方和)
    J = (d_net_def**2 + d_rr_def**2).sum() * (DT/3600.0)
    # Term 2: 平滑正则化
    J += lambda_c*np.sum(dc**2) + lambda_r*np.sum(dr**2)

    # Term 3: 功耗惩罚 (为了在满足 SOC 约束的前提下尽量再省点电)
    Ptot = total_power(c, r)["P_total"]
    J += alpha_power * float(np.mean(Ptot))
    
    return float(J)

def soc_end_from_x(x):
    """约束函数：从优化变量 x 计算最终 SOC"""
    c = x[:N]
    r = x[N:]
    soc, _ = simulate_soc(c, r)
    return soc[-1]

# 定义非线性约束: SOC_end >= SOC_min
nlc = NonlinearConstraint(lambda x: soc_end_from_x(x), lb=SOC_min, ub=np.inf)

# 变量边界
bounds = [(c_min, c_max)]*N + [(r_min, r_max)]*N
# 初始猜测 (x0)
x0 = np.concatenate([np.full(N, 0.40), np.full(N, 0.30)])

# 调用求解器
# 使用 'trust-constr' 算法，它适合处理有约束的大规模非线性问题
res = minimize(objective, x0, method="trust-constr", bounds=bounds, constraints=[nlc],
            options={"maxiter": 600, "gtol": 1e-6, "xtol": 1e-8, "verbose": 0})

print("Optimization success:", res.success)
print("Message:", res.message)

# ==========================================
# 结果提取与展示 (Results & Visualization)
# ==========================================

# 提取最优控制策略
c_opt = res.x[:N]
r_opt = res.x[N:]
soc_o, comps_o = simulate_soc(c_opt, r_opt)
Pavg_o = float(np.mean(comps_o["P_total"]))

print(f"Optimized: P_avg={Pavg_o:.3f} W, SOC_end={soc_o[-1]:.5f}, "
    f"qnet_avg={float(np.mean(q_net(c_opt))):.3f}, Hz_avg={float(np.mean(refresh_hz(r_opt))):.1f}")

# 准备绘图数据
soc_time = np.concatenate([t_hr, [T_hours]])

# SOC 轨迹对比 (Baseline vs Optimized)
fig1 = go.Figure()
fig1.add_trace(go.Scatter(x=soc_time, y=soc_b, mode="lines", name="Baseline (c=1,r=1)",
                        line=dict(color="#d62728", width=3)))
fig1.add_trace(go.Scatter(x=soc_time, y=soc_o, mode="lines", name="Optimized",
                        line=dict(color="#1f77b4", width=3)))
# 添加 SOC_min 警戒线
fig1.add_hline(y=SOC_min, line_dash="dash", line_color="black", annotation_text="SOC_min",
            annotation_position="bottom right")
fig1.update_layout(title="SOC Trajectory (Baseline vs Optimized)", xaxis_title="Time (hours)", yaxis_title="SOC",
                    template="plotly_white")

# 功耗成分饼图对比
labels = ["Idle", "Other", "Radio", "Display"]
values_base = [float(np.mean(comps_b["P_idle"])), float(np.mean(comps_b["P_other"])),
            float(np.mean(comps_b["P_radio"])), float(np.mean(comps_b["P_disp"]))]
values_opt = [float(np.mean(comps_o["P_idle"])), float(np.mean(comps_o["P_other"])),
            float(np.mean(comps_o["P_radio"])), float(np.mean(comps_o["P_disp"]))]

fig2 = make_subplots(rows=1, cols=2, specs=[[{"type":"domain"}, {"type":"domain"}]],
                    subplot_titles=["Baseline Avg Power Breakdown", "Optimized Avg Power Breakdown"])
fig2.add_trace(go.Pie(labels=labels, values=values_base, hole=0.45, sort=False), 1, 1)
fig2.add_trace(go.Pie(labels=labels, values=values_opt, hole=0.45, sort=False), 1, 2)
fig2.update_traces(textinfo="percent+label")
fig2.update_layout(title_text="Power Breakdown Comparison", template="plotly_white")

# 3D 帕累托前沿分析 (Pareto Front Analysis)
# 通过网格搜索 (Grid Search) 遍历常数控制策略，寻找各目标的权衡关系
c_grid = np.linspace(c_min, c_max, 26)
r_grid = np.linspace(r_min, r_max, 26)

cand = []
for cval in c_grid:
    for rval in r_grid:
        # 对每组固定的 (c, r) 进行仿真
        soc, comps = simulate_soc(np.full(N, cval), np.full(N, rval))
        # 记录: [c, r, 网络体验, 刷新率, 功耗, 最终SOC]
        cand.append((cval, rval, float(np.mean(q_net(np.full(N, cval)))), float(np.mean(refresh_hz(np.full(N, rval)))),
                    float(np.mean(comps["P_total"])), soc[-1]))

cand = np.array(cand, dtype=float)

# 计算帕累托前沿 (非支配排序)
# 目标: 最大化体验 (即最小化负体验)，最小化功耗
# obj 矩阵包含我们要最小化的三个维度: [-NetQuality, -RefreshRate, Power]
obj = np.column_stack([-cand[:,2], -cand[:,3], cand[:,4]])
M = obj.shape[0]
pareto = np.ones(M, dtype=bool)

for i in range(M):
    if not pareto[i]:
        continue
    # 检查点 i 是否被其他点支配
    diff = obj - obj[i]
    # 如果存在某个点在所有维度都比 i 更好(或相等)，且至少有一个维度严格更好
    dom = np.all(diff <= 0, axis=1) & np.any(diff < 0, axis=1)
    dom[i] = False # 自己不能支配自己
    if np.any(dom):
        pareto[i] = False # i 被支配了，不是帕累托最优

cand_p = cand[pareto] # 筛选出的帕累托最优解集合

fig3 = go.Figure(data=[go.Scatter3d(
    x=cand_p[:,2], y=(cand_p[:,3]-30)/90, z=cand_p[:,4], mode='markers',
    marker=dict(size=3, color=cand_p[:,5], colorscale='haline', opacity=0.85,
                colorbar=dict(title='', len=0.8)),
    text=[f"c={c:.2f}, r={r:.2f}, SOC_end={s:.2f}" for c,r,s in zip(cand_p[:,0], cand_p[:,1], cand_p[:,5])]
)])
fig3.update_layout(title="Pareto Front",
    scene=dict(
        xaxis=dict(
            showgrid=True,
            gridcolor='#E5E5E5',
            showline=True,
            linewidth=2,
            linecolor="#333333",
            ticks="outside",
            tickwidth=2,
            tickcolor="#333333",
            ticklen=5,range=[0.4,1],dtick=0.1
        ),
        yaxis=dict(
            showgrid=True,
            gridcolor='#E5E5E5',
            showline=True,
            linewidth=2,
            linecolor="#333333",
            ticks="outside",
            tickwidth=2,
            tickcolor="#333333",
            ticklen=5,range=[0.4,1],dtick=0.1
        ),
        zaxis=dict(
            showgrid=True,
            gridcolor='#E5E5E5',
            showline=True,
            linewidth=2,
            linecolor="#333333",
            ticks="outside",
            tickwidth=2,
            tickcolor="#333333",
            ticklen=5,range=[2.71,3.6],dtick=0.3
        ),
        aspectmode='manual',
        aspectratio=dict(x=1, y=0.9, z=0.8),
    ),template="plotly_white"
)

# 导出结果
fig1.show()
fig2.show()
apply_theme(fig3)
fig3.update_scenes(
    xaxis_gridcolor='#E5E5E5',
    yaxis_gridcolor='#E5E5E5',
    zaxis_gridcolor='#E5E5E5',
    xaxis_linecolor='#333333',
    yaxis_linecolor='#333333',
    zaxis_linecolor='#333333'
)

fig3.write_html("pareto_3d.html", config=config)