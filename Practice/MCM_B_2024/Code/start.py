import numpy as np
from sea_property import *
from simulate import *
import plotly.graph_objects as go
from scipy.stats import multivariate_normal

# 位置坐标
position = np.array([5000,5000,-1500])
# 模拟一个海底地形
terrain = TerrainModel()
# 模拟一个洋流场
current = OceanCurrent(0.0, 1.0)
# 模拟一个深潜器
mcms = McmsProperty()
# 模拟节点数
nodes = 180
# 时间步长
t_step = 20
# 粒子数量
n = 10000

predict_3d = go.Figure()
predict_3d, pt = start_simulate(position, n, nodes, t_step, current, mcms, terrain, predict_3d, "#004CFF", "Current 1")
cov = pt.position_cov[-1][0:2, 0:2] / 50 # 50米一个单位
pod = 0.96
max_steps=4100

class BayesianModel:
    def __init__(self, pod: float, cov: np.ndarray):
        # 存在且被发现的概率
        self.cov = cov
        self.pod = pod

        mean = [50,50]

        pos = np.mgrid[0:100:1, 0:100:1]
        rv = multivariate_normal(mean, cov)
        prior = rv.pdf(np.transpose(pos, (1, 2, 0)))
        self.initial_belief_map = prior / np.sum(prior)

    def simulated_search(self, max_steps=500):
        # 重置概率图
        belief_map = self.initial_belief_map.copy()
        # 初始位置
        x_pos = 50
        y_pos = 50
        cum_find_prob = 0.0
        history_found = []

        #循环寻找
        for i in range(max_steps):
            # 计算这一步发现目标的概率增益
            # P(Find Now) = P(Target is here) * POD
            prob_here = belief_map[x_pos, y_pos]
            prob_found_now = prob_here * pod

            # 更新累积发现概率 CDP = 1 - product(1 - p_find_i)
            cum_find_prob += (1 - cum_find_prob) * prob_found_now
            history_found.append(cum_find_prob)

            # --- 贝叶斯更新模型 ---
            # 计算在该位置未发现目标的概率 P(No Detection)
            # P(NoDet) = P(NoDet | Target Here) * P(Target Here) + P(NoDet | Target Not Here) * P(Target Not Here)
            # P(NoDet | Target Here) = 1 - POD
            # P(NoDet | Target Not Here) = 1 (肯定没发现)
            target_here = belief_map[x_pos, x_pos]
            not_find = (1 - pod) * target_here + (1 - target_here)

            # 更新该网格的后验概率 (Posterior)
            # P(Target Here | NoDet) = P(NoDet | Target Here) * P(Target Here) / P(NoDet)
            new_belief = ((1 - pod) * target_here) / not_find

            # 更新其他网格的概率 (它们会略微上升)
            # P(Target at j | NoDet) = P(NoDet | Target at j) * P(Target at j) / P(NoDet)
            # 对于 j != current_loc, P(NoDet | Target at j) = 1

            # 利用向量化操作更新整个地图
            new_belief_map = belief_map / not_find
            new_belief_map[x_pos, y_pos] = new_belief

            # --- 贪婪算法获取最大概率 ---
            max_dx = 0
            max_dy = 0
            s = [-1, 1]
            # 寻找最大概率坐标
            np.random.shuffle(s)
            for dx in s:
                np.random.shuffle(s)
                for dy in s:
                    if belief_map[x_pos + dx, y_pos + dy] > belief_map[x_pos + max_dx, y_pos + max_dy]:
                        max_dx = dx
                        max_dy = dy
            # 更新坐标
            x_pos += max_dx
            y_pos += max_dy
        return history_found


class BayesianModelMultiRescue:
    def __init__(self, pod: float, cov: np.ndarray):
        # 存在且被发现的概率
        self.cov = cov
        self.pod = pod

        mean = [50,50]

        pos = np.mgrid[0:100:1, 0:100:1]
        rv = multivariate_normal(mean, cov)
        prior = rv.pdf(np.transpose(pos, (1, 2, 0)))
        self.initial_belief_map = prior / np.sum(prior)

    def simulated_search(self, max_steps=500):
        # 重置概率图
        belief_map = self.initial_belief_map.copy()
        # 初始位置
        x1_pos = 50
        y1_pos = 50
        x2_pos = 55
        y2_pos = 55
        cum_find_prob = 0.0
        history_found = []

        #循环寻找
        for i in range(max_steps):
            # 计算这一步发现目标的概率增益
            # P(Find Now) = P(Target is here) * POD
            prob_here = belief_map[x1_pos, y1_pos] + belief_map[x2_pos, y2_pos]
            prob_found_now = prob_here * pod

            # 更新累积发现概率 CDP = 1 - product(1 - p_find_i)
            cum_find_prob += (1 - cum_find_prob) * prob_found_now
            history_found.append(cum_find_prob)

            # --- 贝叶斯更新模型 ---
            # 计算在该位置未发现目标的概率 P(No Detection)
            # P(NoDet) = P(NoDet | Target Here) * P(Target Here) + P(NoDet | Target Not Here) * P(Target Not Here)
            # P(NoDet | Target Here) = 1 - POD
            # P(NoDet | Target Not Here) = 1 (肯定没发现)
            target_here = belief_map[x1_pos, y1_pos] + belief_map[x2_pos, y2_pos]
            not_find = (1 - pod) * target_here + (1 - target_here)

            # 更新该网格的后验概率 (Posterior)
            # P(Target Here | NoDet) = P(NoDet | Target Here) * P(Target Here) / P(NoDet)
            new_belief = ((1 - pod) * target_here) / not_find

            # 更新其他网格的概率 (它们会略微上升)
            # P(Target at j | NoDet) = P(NoDet | Target at j) * P(Target at j) / P(NoDet)
            # 对于 j != current_loc, P(NoDet | Target at j) = 1

            # 利用向量化操作更新整个地图
            new_belief_map = belief_map / not_find
            new_belief_map[x1_pos, y1_pos] = new_belief
            new_belief_map[x2_pos, y2_pos] = new_belief

            # --- 贪婪算法获取最大概率 ---
            max_dx = 0
            max_dy = 0
            s = [-1, 1]
            # 寻找最大概率坐标
            np.random.shuffle(s)
            for dx in s:
                np.random.shuffle(s)
                for dy in s:
                    if belief_map[x1_pos + dx, y1_pos + dy] > belief_map[x1_pos + max_dx, y1_pos + max_dy]:
                        max_dx = dx
                        max_dy = dy
            # 更新坐标
            x1_pos += max_dx
            y1_pos += max_dy
            max_dx = 0
            max_dy = 0
            s = [-1, 1]
            # 寻找最大概率坐标
            np.random.shuffle(s)
            for dx in s:
                np.random.shuffle(s)
                for dy in s:
                    if x1_pos == x2_pos + dx and y1_pos == y2_pos + dy:
                        continue
                    if belief_map[x2_pos + dx, y2_pos + dy] > belief_map[x2_pos + max_dx, y2_pos + max_dy]:
                        max_dx = dx
                        max_dy = dy
            # 更新坐标
            x2_pos += max_dx
            y2_pos += max_dy
        return history_found



class BayesianModel_Multi_Losts:
    def __init__(self, pod: float, cov: np.ndarray):
        # 存在且被发现的概率
        self.cov = cov
        self.pod = pod

        mean1 = [35,35]
        mean2 = [65,65]

        pos = np.mgrid[0:100:1, 0:100:1]
        rv1 = multivariate_normal(mean1, cov)
        rv2 = multivariate_normal(mean2, cov)
        prior1 = rv1.pdf(np.transpose(pos, (1, 2, 0)))
        prior2 = rv2.pdf(np.transpose(pos, (1, 2, 0)))
        self.initial_belief_map1 = prior1 / np.sum(prior1)
        self.initial_belief_map2 = prior2 / np.sum(prior2)


    def simulated_search(self, max_steps=500):
        # 重置概率图
        belief_map1 = self.initial_belief_map1.copy()
        belief_map2 = self.initial_belief_map2.copy()
        # 初始位置
        x1_pos = 35
        y1_pos = 35
        x2_pos = 65
        y2_pos = 65
        cum_find_prob1 = 0.0
        cum_find_prob2 = 0.0
        cum_findall_prob = 0.0
        history_found = []
        history_foundall = []

        #循环寻找
        for i in range(max_steps):
            # 计算这一步发现目标的概率增益
            # P(Find Now) = P(Target is here) * POD
            prob_here1 = belief_map1[x1_pos, y1_pos] + belief_map1[x2_pos, y2_pos]
            prob_found_now1 = prob_here1 * pod
            prob_here2 = belief_map2[x1_pos, y1_pos] + belief_map2[x2_pos, y2_pos]
            prob_found_now2 = prob_here2 * pod

            # 更新累积发现概率 CDP = 1 - product(1 - p_find_i)
            cum_find_prob1 += (1 - cum_find_prob1) * prob_found_now1
            cum_find_prob2 += (1 - cum_find_prob2) * prob_found_now2
            print([cum_find_prob1,cum_find_prob2])
            history_found.append(1 - (1 - cum_find_prob1) * (1 - cum_find_prob2))
            history_foundall.append(cum_find_prob1 * cum_find_prob2)

            # --- 贝叶斯更新模型 ---
            # 计算在该位置未发现目标的概率 P(No Detection)
            # P(NoDet) = P(NoDet | Target Here) * P(Target Here) + P(NoDet | Target Not Here) * P(Target Not Here)
            # P(NoDet | Target Here) = 1 - POD
            # P(NoDet | Target Not Here) = 1 (肯定没发现)
            target_here1 = belief_map1[x1_pos, y1_pos] + belief_map1[x2_pos, y2_pos]
            not_find1 = (1 - pod) * target_here1 + (1 - target_here1)
            target_here2 = belief_map2[x1_pos, y1_pos] + belief_map2[x2_pos, y2_pos]
            not_find2 = (1 - pod) * target_here2 + (1 - target_here2)

            # 更新该网格的后验概率 (Posterior)
            # P(Target Here | NoDet) = P(NoDet | Target Here) * P(Target Here) / P(NoDet)
            new_belief1 = ((1 - pod) * target_here1) / not_find1
            new_belief2 = ((1 - pod) * target_here2) / not_find2

            # 更新其他网格的概率 (它们会略微上升)
            # P(Target at j | NoDet) = P(NoDet | Target at j) * P(Target at j) / P(NoDet)
            # 对于 j != current_loc, P(NoDet | Target at j) = 1

            # 利用向量化操作更新整个地图
            new_belief_map1 = belief_map1 / not_find1
            new_belief_map1[x1_pos, y1_pos] = new_belief1
            new_belief_map1[x2_pos, y2_pos] = new_belief1
            new_belief_map2 = belief_map2 / not_find2
            new_belief_map2[x1_pos, y1_pos] = new_belief2
            new_belief_map2[x2_pos, y2_pos] = new_belief2

            # --- 贪婪算法获取最大概率 ---
            max_dx = 0
            max_dy = 0
            s = [-1, 1]
            # 寻找最大概率坐标
            np.random.shuffle(s)
            for dx in s:
                np.random.shuffle(s)
                for dy in s:
                    if belief_map1[x1_pos + dx, y1_pos + dy] + belief_map2[x1_pos + dx, y1_pos + dy] > belief_map1[x1_pos + max_dx, y1_pos + max_dy] + belief_map2[x1_pos + max_dx, y1_pos + max_dy]:
                        max_dx = dx
                        max_dy = dy
            # 更新坐标
            x1_pos += max_dx
            y1_pos += max_dy
            max_dx = 0
            max_dy = 0
            s = [-1, 1]
            # 寻找最大概率坐标
            np.random.shuffle(s)
            for dx in s:
                np.random.shuffle(s)
                for dy in s:
                    if x1_pos == x2_pos + dx and y1_pos == y2_pos + dy:
                        continue
                    if belief_map1[x2_pos + dx, y2_pos + dy] + belief_map2[x2_pos + dx, y2_pos + dy] > belief_map1[x2_pos + max_dx, y2_pos + max_dy] + belief_map2[x2_pos + max_dx, y2_pos + max_dy]:
                        max_dx = dx
                        max_dy = dy
            # 更新坐标
            x2_pos += max_dx
            y2_pos += max_dy
        return history_found, history_foundall



bys1 = BayesianModel(pod, cov)
bys2 = BayesianModelMultiRescue(pod, cov)
history_found1 = bys1.simulated_search(max_steps)
history_found2 = bys2.simulated_search(max_steps)
fig = go.Figure()

fig.add_trace(
    go.Scatter(
        x=np.arange(0, max_steps) / 2,
        y=history_found1,
        mode='lines',
        name='Find One Submersible',
        line=dict(color='#2765F5', width=2)
    )
)
fig.add_trace(
    go.Scatter(
        x=np.arange(0, max_steps) / 2,
        y=history_found2,
        mode='lines',
        name='Use Two Submersibles',
        line=dict(color='#F26F0F', width=2)
    )
)

fig.update_layout(
    title='Deep Sea Search and Rescue Simulation: Cumulative Probability of Success',
    xaxis_title='Search Time (min)',
    yaxis_title='Cumulative Probability of Success',
    template='plotly_white',
    hovermode="x unified",
    legend=dict(yanchor="top", y=0.99, xanchor="left", x=0.01)
)
fig.update_xaxes(dtick=500)
fig.update_yaxes(dtick=0.1, range=[0,1])

config = {
    'toImageButtonOptions': {
        'format': 'svg', # one of png, svg, jpeg, webp
        'filename': 'custom_image',
        'scale': 1 # Multiply title/legend/axis/canvas sizes by this factor
    }
}
fig.write_html("bayesian.html", config=config)
