import polars as pl
import plotly.graph_objects as go
import numpy as np

def kalman_filter_1d(data: np.ndarray, process_var=1e-3, measure_var=1e-2) -> np.ndarray:
    """
    一维卡尔曼滤波器
    data: 1D numpy array
    process_var: 过程噪声方差 Q 越大 → 越灵敏
    measure_var: 测量噪声方差 R 越大 → 越平滑
    """
    n = len(data)
    x = np.zeros(n)      # 状态估计
    p = np.zeros(n)      # 协方差估计
    # 初始值
    x[0] = np.mean(data[0:3])
    # 初始协方差不能太小
    p[0] = max(100, measure_var)
    # 防止除零
    eps = 1e-12
    for j in range(1, n):
        # 预测
        x_pred = x[j-1]
        p_pred = p[j-1] + process_var
        # 避免协方差爆炸
        p_pred = min(p_pred, 1e12)
        # 卡尔曼增益
        denom = p_pred + measure_var + eps
        k = p_pred / denom
        # 限制增益范围
        k = min(max(k, 0.0), 0.999999)
        # 更新
        x[j] = x_pred + k * (data[j] - x_pred)
        p[j] = (1 - k) * p_pred
        # 防止 P 变成负数或 NaN
        p[j] = max(p[j], eps)
    return x


tokyo_female_ar = pl.read_csv("Data/fa.csv")
tokyo_female_tt = pl.read_csv("Data/ft.csv")
tokyo_male_ar = pl.read_csv("Data/ma.csv")
tokyo_male_tt = pl.read_csv("Data/mt.csv")

uci_ar = pl.read_csv("Data/uciar.csv")
uci_tt = pl.read_csv("Data/ucitt.csv")


# 去除watt小于10的行
tokyo_female_ar = tokyo_female_ar.filter(pl.col("watts") > 10)
tokyo_female_tt = tokyo_female_tt.filter(pl.col("watts") > 10)
tokyo_male_ar = tokyo_male_ar.filter(pl.col("watts") > 10)
tokyo_male_tt = tokyo_male_tt.filter(pl.col("watts") > 10)

uci_ar = uci_ar.filter(pl.col("watts") > 10)
uci_tt = uci_tt.filter(pl.col("watts") > 10)


# 进行卡尔曼滤波
tokyo_female_ar_watts = kalman_filter_1d(tokyo_female_ar["watts"].to_numpy(),1e-3,1)
tokyo_female_tt_watts = kalman_filter_1d(tokyo_female_tt["watts"].to_numpy(),1e-3,2)
tokyo_male_ar_watts = kalman_filter_1d(tokyo_male_ar["watts"].to_numpy(),1e-3,1)
tokyo_male_tt_watts = kalman_filter_1d(tokyo_male_tt["watts"].to_numpy(),1e-3,1)

uci_ar_watts = kalman_filter_1d(uci_ar["watts"].to_numpy(),1e-3,1)
uci_tt_watts = kalman_filter_1d(uci_tt["watts"].to_numpy(),1e-3,1)


# 距离单位转换为km并统一
tokyo_male_ar_distance = tokyo_male_ar.select("distance").to_series() / 1000
tokyo_male_tt_distance = tokyo_male_tt.select("distance").to_series() / 1000
if tokyo_male_ar_distance[-1] > tokyo_male_tt_distance[-1]:
    tokyo_male_distance = tokyo_male_tt_distance[-1]
    tokyo_male_ar_distance = tokyo_male_ar_distance / tokyo_male_ar_distance[-1] * tokyo_male_distance
else:
    tokyo_male_distance = tokyo_male_ar_distance[-1]
    tokyo_male_tt_distance = tokyo_male_tt_distance / tokyo_male_tt_distance[-1] * tokyo_male_distance

tokyo_female_ar_distance = tokyo_female_ar.select("distance").to_series() / 1000
tokyo_female_tt_distance = tokyo_female_tt.select("distance").to_series() / 1000
if tokyo_female_ar_distance[-1] > tokyo_female_tt_distance[-1]:
    tokyo_female_distance = tokyo_female_tt_distance[-1]
    tokyo_female_ar_distance = tokyo_female_ar_distance / tokyo_female_ar_distance[-1] * tokyo_female_distance
else:
    tokyo_female_distance = tokyo_female_ar_distance[-1]
    tokyo_female_tt_distance = tokyo_female_tt_distance / tokyo_female_tt_distance[-1] * tokyo_female_distance

uci_ar_distance = uci_ar.select("distance").to_series() / 1000
uci_tt_distance = uci_tt.select("distance").to_series() / 1000
if uci_ar_distance[-1] > uci_tt_distance[-1]:
    uci_distance = uci_tt_distance[-1]
    uci_ar_distance = uci_ar_distance / uci_ar_distance[-1] * uci_distance
else:
    uci_distance = uci_ar_distance[-1]
    uci_tt_distance = uci_tt_distance / uci_tt_distance[-1] * uci_distance


def tokyo_female_draw() -> go.Figure:
    # 使用plotly画线型图，x轴为表格distance列，y轴为表格watt列
    tokyo_female_plt = go.Figure()
    # 给图增加网格
    tokyo_female_plt.update_layout(xaxis=dict(showgrid=True), yaxis=dict(showgrid=True))
    # 增加x轴和y轴的标签
    tokyo_female_plt.update_layout(xaxis_title='Distance (km)', yaxis_title='Power (W)')
    # 设定x轴范围
    tokyo_female_plt.update_xaxes(range=[0, tokyo_female_distance])
    # 设定x轴单位大小
    tokyo_female_plt.update_xaxes(dtick=1)
    # 提取列后转换成series传给plotly才能被识别
    tokyo_female_plt.add_trace(go.Scatter(x=tokyo_female_ar_distance, y=tokyo_female_ar_watts, mode='lines', name='Female All Rounder', line=dict(color='#CC1616',width=2)))
    tokyo_female_plt.add_trace(go.Scatter(x=tokyo_female_tt_distance, y=tokyo_female_tt_watts, mode='lines', name='Female Time Trialist', line=dict(color='#2014FA',width=2)))
    return tokyo_female_plt


def tokyo_male_draw() -> go.Figure:
    tokyo_male_plt = go.Figure()
    tokyo_male_plt.update_layout(xaxis=dict(showgrid=True), yaxis=dict(showgrid=True))
    tokyo_male_plt.update_layout(xaxis_title='Distance (km)', yaxis_title='Power (W)')
    tokyo_male_plt.update_xaxes(range=[0, tokyo_male_distance])
    tokyo_male_plt.update_xaxes(dtick=2)
    tokyo_male_plt.add_trace(go.Scatter(x=tokyo_male_ar_distance, y=tokyo_male_ar_watts, mode='lines', name='Male All Rounder', line=dict(color='#CC1616',width=2)))
    tokyo_male_plt.add_trace(go.Scatter(x=tokyo_male_tt_distance, y=tokyo_male_tt_watts, mode='lines', name='Male Time Trialist', line=dict(color='#2014FA',width=2)))
    return tokyo_male_plt


def uci_draw() -> go.Figure:
    uci_male_plt = go.Figure()
    uci_male_plt.update_layout(
        xaxis=dict(showgrid=True), yaxis=dict(showgrid=True),
        xaxis_title='Distance (km)', yaxis_title='Power (W)'
    )
    uci_male_plt.update_xaxes(range=[0, 21.5],dtick=1)
    uci_male_plt.add_trace(go.Scatter(x=uci_ar_distance, y=uci_ar_watts, mode='lines', name='All Rounder', line=dict(color='#CC1616',width=2)))
    uci_male_plt.add_trace(go.Scatter(x=uci_tt_distance, y=uci_tt_watts, mode='lines', name='Time Trialist', line=dict(color='#2014FA',width=2)))
    return uci_male_plt
