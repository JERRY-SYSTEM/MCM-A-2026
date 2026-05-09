import numpy as np
from scipy.interpolate import RegularGridInterpolator

# --- 采用ENU坐标系 ---
class sea_property:
    def __init__(self):
        self.density_surface = 1025
        self.density_bottom = 1033
        self.h = 600
        self.cda = 0.6 * 7.5

    def density(self, z_position: np.ndarray) -> np.ndarray:
        """
        计算海水密度
        参考：https://journals.ametsoc.org/configurable/content/journals$002fatot$002f20$002f2$002f1520-0426_2003_020_0319_emldfo_2_0_co_2.xml?t:ac=journals%24002fatot%24002f20%24002f2%24002f1520-0426_2003_020_0319_emldfo_2_0_co_2.xml&utm_source=copilot.com
        """
        return self.density_bottom - (self.density_bottom - self.density_surface) * np.exp(z_position / self.h)

# --- 模拟地形 ---
class TerrainModel:
    def __init__(self, grid_number=20, segment_length=1000):
        self.segment_length = segment_length
        self.grid_number = grid_number
        # 初始化地形
        terrain_grid = np.zeros((grid_number + 1, grid_number + 1))
        tmp = np.random.normal(0,segment_length / 3,grid_number + 1)
        terrain_grid[0][0] = tmp[0] - 3000
        for i in range(grid_number):
            terrain_grid[0][i+1] = min(-2500, max(-3500, terrain_grid[0][i] + tmp[i+1]))
        for i in range(grid_number + 1):
            tmp_i = np.random.normal(0,segment_length / 3,grid_number)
            for j in range(grid_number):
                terrain_grid[j+1][i] = min(-2500, max(-3500, terrain_grid[j][i] + tmp_i[j]))
        self.terrain = terrain_grid

    def get_terrain(self, position: np.ndarray) -> float:
        # 创建插值函数
        coordinate = np.linspace(0, self.segment_length * self.grid_number, self.grid_number + 1)
        # method='linear' 是双线性插值，'cubic' 是三次样条插值（更平滑）
        interp_func = RegularGridInterpolator((coordinate, coordinate), self.terrain, method='cubic', bounds_error=False, fill_value=None)

        # 查询任意坐标的 z 值
        point = position[:, 0:2]
        depth = interp_func(point)

        return depth

# --- 模拟洋流 ---
class OceanCurrent:
    def __init__(self, x_ave_speed: float, y_ave_speed: float, segment_length=100, grid_number=200):
        self.segment_length = segment_length
        self.grid_number = grid_number
        # 初始化洋流
        self.current_speed_x = np.zeros((grid_number + 1, grid_number + 1))
        self.current_speed_y = np.zeros((grid_number + 1, grid_number + 1))
        # 随机生成洋流大小方向
        for x in range(grid_number + 1):
            np.random.seed(1)
            x_noise = np.random.normal(0, 0.03, (2, grid_number + 1))
            for y in range(grid_number + 1):
                self.current_speed_x[x][y] = x_noise[0, y] + x_ave_speed
                self.current_speed_y[x][y] = x_noise[1, y] + y_ave_speed

    def get_current(self, position: np.ndarray) -> np.ndarray:
        """
        position: 位置矩阵
        """
        z = position[:, 2]
        # 创建插值函数
        coordinate = np.linspace(0, self.segment_length * self.grid_number, self.grid_number + 1)
        # 三次样条插值
        interp_func_x = RegularGridInterpolator((coordinate, coordinate), self.current_speed_x, method='cubic', bounds_error=False, fill_value=None)
        interp_func_y = RegularGridInterpolator((coordinate, coordinate), self.current_speed_y, method='cubic', bounds_error=False, fill_value=None)

        # 查询任意坐标的 z 值
        point = position[:, 0:2]
        speed_x = interp_func_x(point)
        speed_y = interp_func_y(point)
        #print(speed_x)
        #print(speed_y)

        speed = np.column_stack((speed_x, speed_y))
        speed_n = np.sqrt(speed[:, 0] ** 2 + speed[:, 1] ** 2)

        # 洋流与深度关系
        speed_n = np.where(z < -1000, 0.03 + np.abs(speed_n - 0.03) * np.exp(z/100), speed_n * np.exp(z/100))
        speed_x = speed[:, 0] / speed_n * speed_n
        speed_y = speed[:, 1] / speed_n * speed_n
        #print([speed_x,speed_y])

        # 堆叠回2D矩阵
        return np.column_stack((speed_x, speed_y))