import polars as pl
import plotly.graph_objects as go
import numpy as np

def compute_cum_distance(df: pl.DataFrame) -> pl.Series:
    """
    计算累计距离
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
    return pl.Series("dist_m", distances).cum_sum().alias("cum_distance_m")


gpx = pl.read_csv("Data/uci_pos.csv")

# 计算累计距离
gpx = gpx.with_columns(compute_cum_distance(gpx))

#将起点设置为x-y面原点
lat = gpx["lat"].to_numpy()
lon = gpx["lon"].to_numpy()
ele = gpx["ele"].to_numpy()
distance = gpx["cum_distance_m"].to_numpy()
print(distance)

# 边缘
lat_padding = (lat.max() - lat.min()) * 0.08
lon_padding = (lon.max() - lon.min()) * 0.08

def draw_3d() -> go.Figure:
    track_3d = go.Figure()
    track_3d.add_trace(go.Scatter3d(x=lon, y=lat, z=ele, mode='lines', line=dict(color=ele, colorscale='Jet', width=4)))
    track_3d.update_layout(
        title="2021 Olympic Time Trial course in Tokyo, Japan",
        scene=dict(
            xaxis_title='Longitude',
            yaxis_title='Latitude',
            zaxis_title='Elevation (m)',
            # 可选：让坐标轴比例更自然（视数据范围而定）
            aspectmode='manual',
            aspectratio=dict(x=1, y=1, z=0.8),
            # 设置坐标轴范围
            xaxis=dict(showgrid=True,dtick=lon_padding*5,range=[lon.min()-lon_padding, lon.max()+lon_padding]),
            yaxis=dict(showgrid=True,dtick=lat_padding*5,range=[lat.min()-lat_padding, lat.max()+lat_padding]),
            zaxis=dict(showgrid=True,range=[ele.min(), ele.max()+5])
        ),
        height=800
    )
    return track_3d

def draw_projection() -> go.Figure:
    track_projection = go.Figure()
    track_projection.add_trace(go.Scatter(x=lon, y=lat, mode="lines", line=dict(color="#12A9FF",width=2)))
    track_projection.update_layout(
        title="The Projection of the Trace in 2021 Olympic Time Trial Course",
        xaxis_title='Longitude',
        yaxis_title='Latitude',
        scene=dict(
            # 设置坐标轴范围
            xaxis=dict(showgrid=True,dtick=lon_padding*5,range=[lon.min()-lon_padding, lon.max()+lon_padding]),
            yaxis=dict(showgrid=True,dtick=lat_padding*5,range=[lat.min()-lat_padding, lat.max()+lat_padding])
        )
    )
    return track_projection

def draw_ele():
    track_ele = go.Figure()
    track_ele.add_trace(
        go.Scatter(
            x=distance/1000, y=ele, mode='lines',
            line=dict(color="#F5551D", width=2)
        )
    )
    track_ele.update_layout(
        title="The Elevation of the Trace in 2021 Olympic Time Trial Course",
        xaxis_title='Distance (km)',
        yaxis_title='Elevation (m)',
        scene=dict(
            # 设置坐标轴范围
            xaxis=dict(showgrid=True),
            yaxis=dict(showgrid=True)
        )
    )
    # 设置范围和步长
    track_ele.update_xaxes(dtick=1,range=[0,distance[-1]/1000])
    track_ele.update_yaxes(range=[ele.min(), ele.max()+5])
    return track_ele




'''
import polars as pl
import plotly.graph_objects as go

# 1. 读取 CSV 文件（根据你的实际情况修改路径和文件名）
df = pl.read_csv("your_track.csv")   # 或者: "data/gps_track.csv"

# 2. 确保列名正确（如果列名不同请修改）
# 假设你的 CSV 包含这三列：lat, lon, ele
# 如果列名有大小写差异或空格，也请相应调整

# 转成 numpy array 给 plotly 用（速度更快）
lat = df["lat"].to_numpy()
lon = df["lon"].to_numpy()
ele = df["ele"].to_numpy()

# 3. 创建 3D 折线图
fig = go.Figure(
    data=[
        go.Scatter3d(
            x=lat,           # 经度
            y=lon,           # 纬度
            z=ele,           # 高度
            mode='lines',    # 连线模式
            line=dict(
                color=ele,   # 按高度着色（可选）
                colorscale='Viridis',  # 颜色方案，可换成 'Plasma','Hot','Jet' 等
                width=4,
                # 你也可以固定颜色：color='royalblue'
            ),
            hovertemplate=(
                '纬度: %{x:.6f}<br>'
                '经度: %{y:.6f}<br>'
                '高度: %{z:.1f} m<extra></extra>'
            )
        )
    ]
)

# 4. 设置布局（坐标轴名称 + 美观调整）
fig.update_layout(
    title="3D GPS 轨迹（lat / lon / ele）",
    scene=dict(
        xaxis_title='纬度 (Latitude)',
        yaxis_title='经度 (Longitude)',
        zaxis_title='高度 (m)',
        # 可选：让坐标轴比例更自然（视数据范围而定）
        aspectmode='manual',
        aspectratio=dict(x=1, y=1, z=0.6),
    ),
    width=900,
    height=700,
    margin=dict(l=0, r=0, b=0, t=40)
)

# 5. 显示图形
fig.show()

# 如果想保存成 html 文件（可分享给别人）
# fig.write_html("3d_track.html", include_plotlyjs='cdn')

'''