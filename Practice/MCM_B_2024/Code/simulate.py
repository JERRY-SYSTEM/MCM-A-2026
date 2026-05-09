import numpy as np
from sea_property import *
from mcms_property import *
import polars as pl
from scipy.stats import gaussian_kde
import plotly.graph_objects as go

# ==========================================
# 拉格朗日粒子追踪模型 (Lagrangian Particle Tracking)
# ==========================================
class ParticleTracking:
    def __init__(self, position_mean: np.ndarray, n: int, nodes: int, t_steps: int):
        """
        n: 粒子数量
        nodes: 模拟节点数量
        t_steps: 时间步长 (秒)
        """
        # 创建粒子数
        self.n = n
        # 初始化粒子群 n个样本，3个维度(x, y, z)
        self.part_position = np.ones((n,3)) * position_mean
        self.part_velocity = np.ones((n,3))
        # 初始化节点状态
        self.nodes = np.zeros((nodes,4))
        self.position_mean = [position_mean]
        self.position_std = [np.zeros(3)]
        self.position_cov = [np.zeros((3, 3))]
        self.t_steps = t_steps

    def rk4_step(self, current: OceanCurrent, velocity: np.ndarray) -> np.ndarray:
        """
        龙格-库塔 4阶算法 (RK4 Integration)
        单步 RK4 积分
        :param position: n粒子当前位置 [x, y, z] 矩阵
        :param n: 粒子数
        :param dt: 时间步长 (秒)
        :param current: 海洋环境模型对象
        :param velocity: n粒子速度 [vx, vy, vz] 矩阵
        :param random_noise: 随机噪声 (m/s)
        :return: 新的位置 [x, y, z] 矩阵
        """
        k1 = velocity
        k2 = np.column_stack((current.get_current(self.part_position + 0.5 * self.t_steps * k1), k1[:, 2]))
        k3 = np.column_stack((current.get_current(self.part_position + 0.5 * self.t_steps * k2), k2[:, 2]))
        k4 = np.column_stack((current.get_current(self.part_position + self.t_steps * k3), k3[:, 2]))
        
        # 3. 更新位置
        new_position = self.part_position + (self.t_steps / 6) * (k1 + 2 * k2 + 2 * k3 + k4)
        
        return new_position
    
    def monto_carlo_next(self, current: OceanCurrent, mcms: McmsProperty) -> pl.DataFrame:
        """
        模拟深潜器下一个位置
        :param position: 起始位置 [x, y, z] 矩阵
        :param current: 海洋环境模型对象
        :param mcms: 深潜器参数对象
        :param t_steps: 每个节点的时间步长
        :return: 运动轨迹 [x, y, z] 矩阵
        """
        v_ocean = current.get_current(self.part_position)
        terminal_v = mcms.terminal_velocity(self.part_position)
        noise_i = np.random.normal(0, 0.01, (self.n, 3))
        velocity = np.column_stack((v_ocean,terminal_v)) + noise_i
        #rk4计算
        return self.rk4_step(current, velocity)

    def get_predict(self, current: OceanCurrent, mcms: McmsProperty, terrain: TerrainModel):
        """
        通过预测求均值、标准差和协方差
        """
        position = self.monto_carlo_next(current, mcms)
        mean = position.mean(axis=0)
        cov = np.cov(position, rowvar=False)
        self.position_mean.append(mean)
        self.position_std.append(position.std(axis=0))
        self.position_cov.append(cov)
        terrain_m = terrain.get_terrain(np.array([mean]))
        if terrain_m > mean[2]:
            return True
        else:
            # 构建 KDE 模型 (输入需要转置，即 (3, N))
            kde = gaussian_kde(position.T)
            # 依据原数据的概率密度分布进行重采样
            self.part_position = kde.resample(self.n).T
            return False



def covariance_ring(mean, cov, scale=1.0, n=40):
    eigvals, eigvecs = np.linalg.eigh(cov)
    t = np.linspace(0, 2 * np.pi, n)
    circle = np.stack([np.cos(t), np.sin(t), np.zeros_like(t)], axis=1)
    radii = np.sqrt(eigvals) * scale
    ring = circle @ np.diag(radii) @ eigvecs.T + mean
    return ring

def start_simulate(position: np.ndarray, n: int, nodes: int, t_step: int, current: OceanCurrent, mcms: McmsProperty, terrain: TerrainModel, fig: go.Figure, line_color: str, label: str) -> tuple[go.Figure, ParticleTracking]:
    """
    开始模拟
    """
    pt = ParticleTracking(position, n, nodes, t_step)
    i = 0
    hit_bottom = False
    while i <= nodes and not hit_bottom:
        hit_bottom = pt.get_predict(current, mcms, terrain)
        i+=1

    position_mean = np.vstack(pt.position_mean)
    ring_1s = [covariance_ring(position_mean[i], pt.position_cov[i], 1.0) for i in range(nodes)]
    ring_2s = [covariance_ring(position_mean[i], pt.position_cov[i], 2.0) for i in range(nodes)]

    # 均值路径
    fig.add_trace(
        go.Scatter3d(
            x=position_mean[:-1, 0] - position[0],
            y=position_mean[:-1, 1] - position[1],
            z=position_mean[:-1, 2],
            mode='lines+markers',
            line=dict(color=line_color, width=2),
            marker=dict(size=1, color=line_color),
            name=label
        )
    )

    for i in range(nodes-1):
        r1 = ring_1s[i]
        r2 = ring_1s[i+1]
        x = np.vstack([r1[:,0],r2[:,0]])
        y = np.vstack([r1[:,1],r2[:,1]])
        z = np.vstack([r1[:,2],r2[:,2]])
        fig.add_trace(
            go.Surface(
                x=x - position[0], y=y - position[1], z=z,
                colorscale=[[0,"#FF0044"],[1,"#FF0044"]],
                opacity=0.3,
                showscale=False,
                surfacecolor=np.zeros_like(x),
                name='Ellipsoid'
            )
        )
        r1 = ring_2s[i]
        r2 = ring_2s[i+1]
        x = np.vstack([r1[:,0],r2[:,0]])
        y = np.vstack([r1[:,1],r2[:,1]])
        z = np.vstack([r1[:,2],r2[:,2]])
        fig.add_trace(
            go.Surface(
                x=x - position[0], y=y - position[1], z=z,
                colorscale=[[0,"#FFCC00"],[1,"#FFCC00"]],
                opacity=0.3,
                showscale=False,
                surfacecolor=np.zeros_like(x),
                name='Ellipsoid'
            )
        )

    return fig, pt