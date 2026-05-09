import numpy as np
from scipy.optimize import curve_fit
import plotly.graph_objects as go

#定义模型函数
# tt计时选手
# sp冲刺选手
def Pt_t_tt_m(t, w_, pmax, cp):
    cpttf = 3600
    a = 45.4 #20
    short_term =  ( ( w_ / t ) * 
            ( 1 - np.exp(-t * ( ( pmax - cp ) / w_ ) ) ) + cp )
    return np.where(t <= cpttf, short_term, short_term - a * np.log(t / cpttf))

def Pt_t_ar_m(t, w_, pmax, cp):
    cpttf = 3000
    a = 49.7
    short_term =  ( ( w_ / t ) * 
            ( 1 - np.exp(-t * ( ( pmax - cp ) / w_ ) ) ) + cp )
    return np.where(t <= cpttf, short_term, short_term - a * np.log(t / cpttf))

def Pt_t_tt_f(t, w_, pmax, cp):
    cpttf = 3600
    a = 40.4 #15
    short_term =  ( ( w_ / t ) * 
            ( 1 - np.exp(-t * ( ( pmax - cp ) / w_ ) ) ) + cp )
    return np.where(t <= cpttf, short_term, short_term - a * np.log(t / cpttf))

def Pt_t_ar_f(t, w_, pmax, cp):
    cpttf = 2400
    a = 36.3
    short_term =  ( ( w_ / t ) * 
            ( 1 - np.exp(-t * ( ( pmax - cp ) / w_ ) ) ) + cp )
    return np.where(t <= cpttf, short_term, short_term - a * np.log(t / cpttf))

# 初始值
p0 = [16000, 1200, 300]

# 参数边界（避免 w_ → 0 或 pmax-cp 过大）
bounds = (
    [1e-6, 0, 0],     # 下界
    [1e9, 1e9, 1e9]    # 上界
)


def power_plot() -> go.Figure:
    # 拟合
    # 表中数据
    t_data_tt_m = np.array([5,60,300])
    y_data_tt_m = np.array([15.88,8.40,5.53])
    # 单位体重功率乘运动员平均体重
    y_data_tt_m = y_data_tt_m * 72.2
    popt_tt_m, _ = curve_fit(Pt_t_tt_m, t_data_tt_m, y_data_tt_m, p0 = p0, bounds=bounds)

    t_data_ar_m = np.array([5,60,300])
    y_data_ar_m = np.array([15.07,7.09,4.70])
    y_data_ar_m = y_data_ar_m * 72.2
    popt_ar_m, _ = curve_fit(Pt_t_ar_m, t_data_ar_m, y_data_ar_m, p0 = p0, bounds=bounds)

    t_data_tt_f = np.array([5,60,300])
    y_data_tt_f = np.array([15.11,8.29,5.31])
    y_data_tt_f = y_data_tt_f * 57.9
    popt_tt_f, _ = curve_fit(Pt_t_tt_f, t_data_tt_f, y_data_tt_f, p0 = p0, bounds=bounds)

    t_data_ar_f = np.array([5,60,300])
    y_data_ar_f = np.array([11.66,5.57,3.09])
    y_data_ar_f = y_data_ar_f * 57.9
    popt_ar_f, _ = curve_fit(Pt_t_ar_f, t_data_ar_f, y_data_ar_f, p0 = p0, bounds=bounds)

    print("tm: ",popt_tt_m,"\n")
    print("am: ",popt_ar_m,"\n")
    print("tf: ",popt_tt_f,"\n")
    print("af: ",popt_ar_f,"\n")

    # 使用plotly画函数图
    # 创建Figure对象
    fig = go.Figure()
    # 给图增加网格
    fig.update_layout(xaxis=dict(showgrid=True), yaxis=dict(showgrid=True))
    # 增加x轴和y轴的标签
    fig.update_layout(xaxis_title='Time (s)', yaxis_title='Power (W)')
    # 使用内置模板seaborn
    fig.update_layout(template='seaborn')
    xdatas = np.linspace(5, 3800, 250) # 生成x数据
    fig.add_trace(go.Scatter(x=xdatas, y=Pt_t_tt_m(xdatas, *popt_tt_m), mode='lines', name='Time Trialist (Male)', line=dict(color='#1518E8',width=3))) # 添加拟合曲线
    fig.add_trace(go.Scatter(x=xdatas, y=Pt_t_ar_m(xdatas, *popt_ar_m), mode='lines', name='All Rounder (Male)', line=dict(color='#23EFFA',width=3)))
    fig.add_trace(go.Scatter(x=xdatas, y=Pt_t_tt_f(xdatas, *popt_tt_f), mode='lines', name='Time Trialist (Female)', line=dict(color='#F22013',width=3)))
    fig.add_trace(go.Scatter(x=xdatas, y=Pt_t_ar_f(xdatas, *popt_ar_f), mode='lines', name='All Rounder (Female)', line=dict(color='#9913F2',width=3)))
    return fig
