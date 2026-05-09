import plotly.graph_objects as go

# theme.py

def get_theme():
    return dict(
        layout=go.Layout(
            font=dict(
                family="Times New Roman",
                size=16,
                color="#000000"
            ),
            title=dict(
                font=dict(
                    family="Times New Roman",
                    size=28,
                    color="#333333"
                ),
                x=0.5,  # Center the title
                xanchor='center'
            ),
            xaxis=dict(
                title=dict(
                    font=dict(
                        family="Times New Roman",
                        size=24,
                        color="#333333"
                    )
                ),
                showgrid=True,
                gridcolor="#E5E5E5",
                zeroline=True,
                zerolinecolor="#E5E5E5",
                showline=True,
                linewidth=2,
                linecolor="#333333",
                ticks="outside",
                tickwidth=2,
                tickcolor="#333333",
                ticklen=5
            ),
            yaxis=dict(
                title=dict(
                    font=dict(
                        family="Times New Roman",
                        size=24,
                        color="#333333"
                    )
                ),
                showgrid=True,
                gridcolor="#E5E5E5",
                zeroline=True,
                zerolinecolor="#E5E5E5",
                showline=True,
                linewidth=2,
                linecolor="#333333",
                ticks="outside",
                tickwidth=2,
                tickcolor="#333333",
                ticklen=5
            ),
            margin=dict(
                l=50,  # Left margin
                r=50,  # Right margin
                t=50,  # Top margin
                b=50   # Bottom margin
            ),
            plot_bgcolor="#FFFFFF",
            paper_bgcolor="#FFFFFF",
        )
    )

config = {
    'toImageButtonOptions': {
        'format': 'svg', # one of png, svg, jpeg, webp
        'filename': 'custom_image',
        'scale': 1 # Multiply title/legend/axis/canvas sizes by this factor
    }
}

def apply_theme(fig):
    theme = get_theme()
    fig.update_layout(theme['layout'])
