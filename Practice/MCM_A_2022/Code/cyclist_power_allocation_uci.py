import numpy as np
import polars as pl
from scipy.optimize import minimize
import plotly.graph_objects as go
from plotly.subplots import make_subplots

class CyclistModel:
    def __init__(self, m:float, w_: float, pmax: float, cp: float, v_wind: float, wind_degree: float):
        """
        m: 人和车的总重量
        cp: 临界功率
        """
        self.m = m
        # 空气阻力系数
        self.CdA = 0.32
        # 滚动阻力系数
        self.cr = 0.005
        # 空气密度
        self.air_density = 1.225
        # 重力加速度
        self.g = 9.81
        # 传动系统效率
        self.eta = 0.96
        # 无氧做功容量 (W'): 超过 CP 后可用的“电池”容量
        self.w_prime = 20000.0  # Joules
        # 第一问算出的参数
        self.w_ = w_
        self.pmax = pmax
        self.cp = cp
        # 风速
        self.v_wind = v_wind
        self.wind_degree = wind_degree

    def max_avaliable_power(self, t: float) -> float:
        """
        计算当前状态下理论能保持的最大功率
        输入三个参数，输出能保持的最大功率
        """
        if t == 0:
            return self.pmax
        p = ( ( self.w_ / t ) * 
            ( 1 - np.exp(-t * ( ( self.pmax - self.cp ) / self.w_ ) ) ) + self.cp )
        return min(self.pmax, p)

    # 重力计算
    def f_grav(self, angle: float) -> float:
        return self.m * self.g * np.sin(angle)

    # 滚动阻力计算
    def f_roll(self, angle: float) -> float:
        return self.cr * self.m * self.g * np.cos(angle)

    # 风阻
    def f_wind(self, v_cyclist: float, v_wind=0) -> float:
        """
        v_wind: 速度方向的风速分量，即-1*迎面风速
        """
        return 0.5 * self.air_density * self.CdA * (v_cyclist - v_wind) ** 2



def solve_system_dynamics(power_array, condition: CyclistModel, slope, vmax, dx, v_start: float, degree: float):
    """
    前向积分求解器 (Forward Integration)。
    根据给定的功率分布 P(s)，计算速度 v(s) 和 生理状态 W_bal(s)。
    
    输入:
        power_profile: 功率数组 [P_0, P_1, ...]
        params: CyclistModel 对象
        slope: 坡度数组
        dx: 空间步长
        v_start: 初始速度
        degree: 速度方向
    输出:
        total_time: 当前时间
        v_traj: 速度轨迹
        w_traj: 能量轨迹
    """
    n = len(power_array)

    # 初始化状态数组
    v_traj = np.zeros(n)
    w_traj = np.zeros(n)

    # 设置初始条件
    # 假设有一个行进间起步速度 (避免除以零)
    v_traj[0] = v_start
    # 满状态出发
    w_traj[0] = condition.w_prime
    # 记录实际受限后的功率
    real_power_traj = np.zeros(n)
    # 时长
    current_time = 0.0
    # 能量损失为0
    energe_loss = 0.0

    # 调试使用的部分值
    net_w_traj = np.zeros(n)
    e_k_traj = np.zeros(n)
    f_resist_traj = np.zeros(n)
    f_drive_traj = np.zeros(n)

    # --- 逐步积分循环 ---
    for i in range(n-1):
        # - 获取当前状态 -
        v_current = v_traj[i]
        p_current = power_array[i]
        w_current = w_traj[i]
        #坡度角
        angle = np.arctan(slope[i])

        pmax_current = condition.max_avaliable_power(current_time)

        # 优化器想输出 P_req，但实际受限于生理极限
        # 如果优化器给出的 P > P_max(t)，则被物理截断
        real_power_traj[i] = min(power_array[i], pmax_current)

        # - 计算通过这一段路所需的时间 (dt = ds / v) -
        # 显式欧拉法的近似
        dt = dx / v_current

        # - 更新生理状态 -
        if p_current >= condition.cp:
            # 消耗模式
            w_next = w_current - (p_current - condition.cp) * dt
        else:
            # https://journals.humankinetics.com/downloadpdf/view/journals/ijspp/16/11/article-p1561.pdf
            # 恢复模式 Skiba Non-linear Recovery
            # 恢复速率取决于还剩多少空间 (W'_orig - W_curr)
            # 这是一个简化的指数恢复线性化实现
            # 如果 W_curr 接近 W_prime，恢复项趋近于 0
            # 如果 W_curr 接近 0，恢复最快
            # wprime： 你的总无氧容量（单位 J）
            # w_current： 当前时刻剩余的 W′（单位 J）
            # cp： 临界功率（单位 W）
            # p_current： 当前功率（单位 W
            w_next = w_current + (w_current - condition.w_prime) * (1 - np.exp((p_current - condition.cp) / w_current * dt))
            #w_next = w_current + (condition.w_prime - w_current) / (546 * np.exp(condition.cp - p_current))

        # 物理限制：不能充爆，也不能透支(透支在优化函数里惩罚，这里只做截断防止数学错误)
        if w_next > condition.w_prime:
            w_next = condition.w_prime

        # - 更新物理状态 -
        # 计算风速分量
        v_wind = condition.v_wind
        if v_wind > 0:
            v_wind = v_wind * np.cos(condition.wind_degree - degree)
        else:
            # 生成一个全0列表
            v_wind = 0 * degree

        # 计算阻力
        f_resist = condition.f_grav(angle) + condition.f_roll(angle) + condition.f_wind(v_current, v_wind[i])
        f_resist_traj[i] = f_resist

        # - 驱动力(考虑传动效率) -
        f_drive = (p_current * condition.eta) / v_current
        f_drive_traj[i] = f_drive

        # - 净功 -
        net_w = (f_drive - f_resist) * dx
        net_w_traj[i] = net_w

        # - 动能更新，同时防止速度<=0 -
        e_k_next = 0.5 * condition.m * v_current ** 2 + net_w
        if e_k_next < 0:
            v_next = np.sqrt(2 / condition.m)
        else:
            v_next = np.sqrt(2 * e_k_next / condition.m)

        # 判断弯道最大速率是否需要减速
        # 排除vmax大于车手极限速度情况
        if vmax[i] > 25 and v_next > vmax[i]:
            e_k_max = 0.5 * condition.m * vmax[i] ** 2
            energe_loss += e_k_next - e_k_max
            v_next = vmax[i]
            e_k_next = e_k_max

        e_k_traj[i] = e_k_next

        # - 储存下一刻状态 -
        v_traj[i+1] = v_next
        w_traj[i+1] = w_next
        current_time += dt

    return current_time, w_traj, e_k_traj, energe_loss, v_traj, f_resist_traj, f_drive_traj, net_w_traj



def objective_function(power_condition, condition: CyclistModel, slope, vmax, dx, v_start: float, degree):
    """
    优化器的目标函数。
    计算总时间，并加上对不合理物理行为的惩罚。
    """
    # 运行动力学模拟
    t_total, w_traj, e_k_traj, energe_loss, _, _, _, _ = solve_system_dynamics(power_condition, condition, slope, vmax, dx, v_start, degree)

    penalty = 0.0

    # --- 约束1：能量耗尽惩罚 ---
    min_w = np.min(w_traj)
    if min_w < 0:
        # 如果透支，施加极重的惩罚
        # 惩罚大小与透支深度成正比，引导优化器回到正值
        penalty += 2e5 * abs(min_w)

    # --- 约束2：动能过小惩罚 ---
    min_e_k = np.min(e_k_traj)
    if min_e_k < 0:
        penalty += 2e2 * abs(min_e_k)

    # --- 约束3：弯道能量损失惩罚
    penalty += 1e3 * energe_loss

    # --- 约束4：终点能量利用惩罚 ---
    # 理论最优解：在终点线恰好耗尽 W' (Swain, 1997)
    # 如果剩太多，说明骑得太慢；如果透支，上面已经进行惩罚
    w_end = w_traj[-1]
    if w_end > 0:
        penalty += 50 * w_end  # 权重较小，只是为了鼓励用完能量

    # --- 约束5: 功率平滑性 (Regularization) ---
    # 避免功率剧烈抖动，符合人类操作习惯
    p_diff = np.diff(power_condition)
    penalty += 0.05 * np.sum(p_diff ** 2)

    return t_total + penalty



def compute_cum_distance(df: pl.DataFrame) -> tuple[np.ndarray, pl.Series]:
    """
    计算累计距离
    df: Dataframe表
    """
    # 提取 numpy 数组（最快）
    lat = df["lat"].to_numpy()
    lon = df["lon"].to_numpy()
    
    # 前一行数据（第一行为 NaN）
    lat_prev = np.roll(lat, 1)
    lon_prev = np.roll(lon, 1)
    lat_prev[0] = lat[0]   # 第一点距离设为 0
    lon_prev[0] = lon[0]
    
    # Haversine 向量化
    dlat = np.radians(lat - lat_prev)
    dlon = np.radians(lon - lon_prev)
    a = np.sin(dlat/2)**2 + np.cos(np.radians(lat_prev)) * np.cos(np.radians(lat)) * np.sin(dlon/2)**2
    c = 2 * np.arctan2(np.sqrt(a), np.sqrt(1-a))
    distances = 6365000 * c
    distances[0] = 0.0  # 第一段为 0
    
    # 转回 Polars 并累加
    return distances, pl.Series("d", distances).cum_sum().alias("cum_distance")



def compute_distance_next(lat: np.ndarray, lon: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """
    计算当前点和后面点的经度和纬度差
    """
    # 后一个点坐标
    lat_next = np.roll(lat, -1)
    lon_next = np.roll(lon, -1)
    lat_next[-1] = lat[-1]
    lon_next[-1] = lon[-1]

    dlat_angle = np.radians(lat_next - lat)
    dlon_angle = np.radians(lon_next - lon)
    a_lat = np.sin(dlat_angle / 2) ** 2
    a_lon = np.cos(np.radians(lat_next)) * np.cos(np.radians(lat)) * np.sin(dlon_angle / 2) ** 2
    c_lat = 2 * np.arctan2(np.sqrt(a_lat), np.sqrt(1 - a_lat)) * 6365000
    c_lon = 2 * np.arctan2(np.sqrt(a_lon), np.sqrt(1 - a_lon)) * 6365000

    return c_lat, c_lon



def compute_degrees(df: pl.DataFrame) -> np.ndarray:
    """
    计算该点速度方向
    distance: 到前面点的距离
    """
    lat = df["lat"].to_numpy()
    lon = df["lon"].to_numpy()
    
    # 前一行数据（第一行为 NaN）
    # 前一个点坐标
    lat_prev = np.roll(lat, 1)
    lon_prev = np.roll(lon, 1)
    lat_prev[0] = lat[0]
    lon_prev[0] = lon[0]

    # - 计算平均斜率作为该点处瞬时方向 -
    # 计算到前一点割线方向角
    degrees_prev = np.arctan2((lat - lat_prev), (lon - lon_prev))
    degrees_next = np.roll(degrees_prev, -1)
    degrees_next[-1] = degrees_prev[-1]
    return (degrees_prev + degrees_next) * 0.5


def get_data(csv_path="Data", segment_length=50):
    """
    获取CSV数据并处理
    """
    gpx = pl.read_csv(csv_path + "/uci_pos.csv")
    # 计算累计距离
    gpx = gpx.with_columns(compute_cum_distance(gpx))
    cum_distance = gpx["cum_distance"].to_numpy()
    degrees = compute_degrees(gpx)
    lat = gpx["lat"].to_numpy()
    lon = gpx["lon"].to_numpy()
    gpx_ele = pl.read_csv(csv_path + "/uci_ele.csv")
    ele = gpx_ele["ele"].to_numpy()
    ele_distance = gpx_ele["distance"].to_numpy()

    # - 数据重采样 (Resample) 到固定步长 (segment_len) -
    # 原始 GPS 数据点间距不均，必须插值到固定网格 (如每 50m) 才能用于优化模型
    distance_new = np.arange(0,cum_distance[-1],segment_length)
    # 对海拔进行插值
    ele_new = np.interp(distance_new, ele_distance, ele)
    # 对方向角进行插值
    degree_new = np.interp(distance_new, cum_distance, degrees)
    # 对经度插值
    lon_new = np.interp(distance_new, cum_distance, lon)
    # 对纬度插值
    lat_new = np.interp(distance_new, cum_distance, lat)

    # - 计算接下来一段路允许的最大速度 -
    # 通过方向角计算斜率
    degree_new_next = np.roll(degree_new, -1)
    degree_new_next[-1] = degree_new[0]
    k_new = np.tan(degree_new)
    k_new_next = np.tan(degree_new_next)

    # 估算曲率
    k_change = np.abs(k_new_next - k_new)
    # 如果前后k相等就写一个极小值
    k_change = np.where(k_change == 0, 1e-8, k_change)

    # 获取经度纬度改变量
    c_lat, c_lon = compute_distance_next(lat_new,lon_new)
    r = np.sqrt(1 + k_new ** 2) / np.abs(k_change) * np.abs(c_lat + k_new_next * c_lon)

    # - 计算坡度 (Slope) 并平滑 -
    # 真实 GPS 海拔极度抖动，直接微分得到的坡度不可用，必须平滑
    # 使用 Polars rolling/Numpy 的卷积平滑
    # 坡度 slope = d_ele / d_s
    slope_raw = np.gradient(ele_new, segment_length)
    # 简单移动平均平滑 (Window size = 5个点 = 5x步长)
    window_size = 3
    slope_smooth = np.convolve(slope_raw, np.ones(window_size) / window_size, mode="same")

    # 边界处理 (平滑会导致边缘失真)
    slope_smooth[0] = slope_smooth[1]
    slope_smooth[-1] = slope_smooth[-2]

    return distance_new, slope_smooth, segment_length, r, degree_new, gpx, gpx_ele



def start_optimize(data: str, filename: str, segment_length: int):
    # - 绘图 -
    plots = make_subplots(
        rows=4, cols=1, shared_xaxes=True, vertical_spacing=0.03,
        subplot_titles=()
    )

    # 赛道数据
    distance, slope, dx, r, degree, gpx, gpx_ele_df = get_data(data, segment_length)
    # 天气数据
    v_wind = 0
    wind_degree = np.radians(79)

    # 海拔图
    gpx_ele = gpx_ele_df["ele"].to_numpy()
    gpx_distance = gpx_ele_df["distance"].to_numpy()
    plots.add_trace(
        go.Scatter(
            x=gpx_distance / gpx_distance[-1] * distance[-1] / 1000, y=gpx_ele, fill='tozeroy',
            mode='lines', name = "Elevation", line=dict(color='#CC1616', width=2)
        ),
        row=1, col=1
    )

    # --- TT手 ---
    """
    m = 72.2 + 8
    w_ = 16213.27090871
    pmax = 1265.63339256
    cp = 345.22176581
    """
    m = 57.9 + 8
    w_ = 13780.70507366
    pmax = 955.30285167
    cp = 261.51332909
    color = "#2014FA"
    condition = CyclistModel(m, w_, pmax, cp, v_wind, wind_degree)
    # 估算最大速度，弯道最大倾斜角50度
    vmax = np.sqrt( r * condition.g * np.tan(np.radians(50)))
    # 估算初始速度
    v_start = np.power((cp * 2) / condition.CdA / condition.air_density, 1/3)
    # - 初始猜测 -
    # 猜测骑手全程以 CP 骑行，这是一个非常稳健的起点
    x0 = np.full(len(distance),cp)

    # - 变量边界 (Bounds) -
    # 功率必须在 0 到 P_max 之间
    bounds = [(0, pmax) for _ in range(len(distance))]

    # - 调用 SciPy 优化器 -
    # 使用 SLSQP (Sequential Least SQuares Programming)，适合带约束的非线性优化
    result_tt = minimize(
        objective_function,
        x0,
        args=(condition, slope, vmax, dx, v_start, degree),
        method='SLSQP',
        bounds=bounds,
        options={'maxiter': 200, 'ftol': 1e-4, 'disp': True}
    )

    # - 带入优化结果 -
    time_tt, w_traj_tt, _, _, v_traj_tt, _, _, _ = solve_system_dynamics(result_tt.x, condition, slope, vmax, dx, v_start, degree)

    # 功率图
    plots.add_trace(
        go.Scatter(
            x=distance / 1000, y=result_tt.x,
            mode="lines", name="Time Trial", line=dict(color=color, width=2),
        ),
        row=2, col=1
    )
    # 添加 CP 参考线
    plots.add_hline(
        y=cp, line_dash="dash", line_color=color, line_width=2,
        annotation_text="Critical Power (CP)", row=2, col=1
    )
    # 速度图
    plots.add_trace(
        go.Scatter(
            x=distance / 1000, y=v_traj_tt,
            mode="lines", name="Time Trial", line=dict(color=color, width=2)
        ),
        row=3, col=1
    )
    # 能量图
    plots.add_trace(
        go.Scatter(
            x=distance / 1000, y=w_traj_tt / 1000,
            mode="lines", name="Time Trial", line=dict(color=color, width=2)
        ),
        row=4, col=1
    )

    # --- AR手 ---
    """
    m = 72.2 + 8
    w_ = 13165.73065789
    pmax = 1238.42840104
    cp = 295.45423116
    """
    m = 72.2 + 8
    w_ = 11333.37644199
    pmax = 750.04477698
    cp = 141.1330823
    color = "#F07700"
    condition = CyclistModel(m, w_, pmax, cp, v_wind, wind_degree)
    vmax = np.sqrt( r * condition.g * np.tan(np.radians(50)))
    v_start = np.power((cp * 2) / condition.CdA / condition.air_density, 1/3)
    x0 = np.full(len(distance),cp)
    bounds = [(0, pmax) for _ in range(len(distance))]
    result_ar = minimize(
        objective_function,
        x0,
        args=(condition, slope, vmax, dx, v_start, degree),
        method='SLSQP',
        bounds=bounds,
        options={'maxiter': 200, 'ftol': 1e-4, 'disp': True}
    )
    time_ar, w_traj_ar, _, _, v_traj_ar, _, _, _ = solve_system_dynamics(result_ar.x, condition, slope, vmax, dx, v_start, degree)
    plots.add_trace(
        go.Scatter(
            x=distance / 1000, y=result_ar.x,
            mode="lines", name="All Round", line=dict(color=color, width=2),
        ),
        row=2, col=1
    )
    plots.add_hline(
        y=cp, line_dash="dash", line_color=color, line_width=2,
        annotation_text="Critical Power (CP)", row=2, col=1
    )
    plots.add_trace(
        go.Scatter(
            x=distance / 1000, y=v_traj_ar,
            mode="lines", name="All Round", line=dict(color=color, width=2)
        ),
        row=3, col=1
    )
    plots.add_trace(
        go.Scatter(
            x=distance / 1000, y=w_traj_ar / 1000,
            mode="lines", name="All Round", line=dict(color=color, width=2)
        ),
        row=4, col=1
    )

    plots.update_layout(title_text="Model", template="seaborn", hovermode="x unified", height=1200)
    plots.update_yaxes(title_text="Elevation (m)", range=[0, np.max(gpx_ele) + 1], dtick=1, row=1, col=1)
    plots.update_yaxes(title_text="Power (W)", range=[min(np.min(result_tt.x), np.min(result_ar.x), cp) - 10,max(np.max(result_tt.x), np.max(result_ar.x), cp) + 10], dtick=50, row=2, col=1)
    plots.update_yaxes(title_text="Speed (m/s)", range=[min(np.min(v_traj_tt), np.min(v_traj_ar)) - 1, max(np.max(v_traj_tt), np.max(v_traj_ar)) + 1], dtick=2, row=3, col=1)
    plots.update_yaxes(title_text="W' (kJ)", range=[0, 20], dtick=2, row=4, col=1)
    plots.update_xaxes(title_text="Distance (km)", dtick = np.floor(distance[-1] / 1000) / 5, row=4, col=1)

    plots.write_html(filename + "_TT_" + str(time_tt) + "_AR_" + str(time_ar) + ".html")