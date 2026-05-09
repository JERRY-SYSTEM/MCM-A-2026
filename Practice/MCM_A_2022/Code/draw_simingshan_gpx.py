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


gpx = pl.read_csv("Data/simingshan.csv")

# 计算累计距离
gpx = gpx.with_columns(compute_cum_distance(gpx))

#将起点设置为x-y面原点
lat = gpx["lat"].to_numpy()
lon = gpx["lon"].to_numpy()
ele = gpx["ele"].to_numpy()
distance = gpx["cum_distance_m"].to_numpy()

# 边缘
lat_padding = (lat.max() - lat.min()) * 0.08
lon_padding = (lon.max() - lon.min()) * 0.08

def draw_3d() -> go.Figure:
    track_3d = go.Figure()
    track_3d.add_trace(
        go.Scatter3d(
            x=lon, y=lat, z=ele, mode='lines',
            line=dict(color=ele, colorscale='Jet', width=4)
        )
    )
    # 添加一条起点到终点的直线
    track_3d.add_trace(
        go.Scatter3d(
            x=[lon[0], lon[-1]], y=[lat[0], lat[-1]], z=[ele[0], ele[-1]], mode='lines',
            line=dict(color=[ele[0], ele[-1]], colorscale='Jet', width=4)
        )
    )
    track_3d.update_layout(
        title="Own Design",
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
        scene=dict(
            xaxis_title='Longitude',
            yaxis_title='Latitude',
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
            x=distance, y=ele, mode='lines',
            line=dict(color="#F5551D", width=2)
        )
    )
    track_ele.update_layout(
        title="The Elevation of the Trace in 2021 Olympic Time Trial Course",
        scene=dict(
            xaxis_title='Distance (m)',
            yaxis_title='Elevation (m)',
            # 设置坐标轴范围
            xaxis=dict(showgrid=True,dtick=1000,range=[0,distance[-1]]),
            yaxis=dict(showgrid=True,range=[ele.min(), ele.max()+5])
        )
    )
    return track_ele