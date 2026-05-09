import numpy as np
from sea_property import *
from simulate import *
import plotly.graph_objects as go
from pathlib import Path
# 创建路径对象并创建目录
Path("csv").mkdir(parents=True, exist_ok=True)

config = {
    'toImageButtonOptions': {
        'format': 'svg', # one of png, svg, jpeg, webp
        'filename': 'custom_image',
        'scale': 1 # Multiply title/legend/axis/canvas sizes by this factor
    }
}


tracks = go.Figure()
probablity = go.Figure()

for j in range(5):
    for i in range(20):
        result = pl.read_csv(f"csv/{str(j)}_{str(i)}.csv")
        x = result["x"].to_numpy()
        y = result["y"].to_numpy()
        z = result["z"].to_numpy()
        tracks.add_trace(
            go.Scatter3d(
                x=x, y=y, z=z, mode='lines',
                line=dict(color="#0052FF", width=2),
                showlegend=False
            )
        )
        probablity.add_trace(
            go.Scatter3d(
                x=[x[-1]], y=[y[-1]], z=[z[-1]], mode='markers', marker=dict(size=2, color="#FF5D00", opacity=0.4)
            )
        )

tracks.update_layout(
    title="Possible Tracks",
    scene=dict(zaxis_title = "Depth (m)")
    
)
min = 15
max = 200
tracks.update_xaxes(range=[min, max])
tracks.update_yaxes(range=[min, max])
tracks.write_html("tracks.html",config=config)
probablity.update_layout(
    title="Possible Positions After",
    scene=dict(zaxis_title = "Depth (m)")
)
probablity.update_xaxes(range=[min, max])
probablity.update_yaxes(range=[min, max])
probablity.write_html("probablity.html",config=config)
