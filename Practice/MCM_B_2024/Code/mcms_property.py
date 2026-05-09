import numpy as np
from sea_property import sea_property

sea = sea_property()

class McmsProperty:
    def __init__(self):
        self.m = 10323
        self.g = 9.81
        self.v = 10

    def volume_in_deepsea(self, position: np.ndarray):
        """
        参数：
        根据深度计算船体被压缩后的体积
        position: 位置向量矩阵
        返回：船体被压缩后的体积
        参考文献:
        Roark's Formulas for Stress and Strain
        Link: https://www.accessengineeringlibrary.com/content/book/9780071742474
        """
        # 水压
        pressure = -position[:, 2] * sea.density(position[:, 2]) * self.g

        # 线性弹性压缩公式
        return self.v * (1 - pressure / 50e9)
    
    def terminal_velocity(self, position: np.ndarray):
        """
        参数：
        根据深度计算终端速度
        position: n个粒子位置矩阵
        返回：n个粒子的终端速度向量
        """
        # 重力
        f_gravity = self.m * self.g
        # 浮力
        f_buoyancy = sea.density(position[:, 2]) * self.volume_in_deepsea(position) * self.g
        # 净力
        f_net = f_buoyancy - f_gravity
        # 终端速度
        terminal_v =  np.sqrt((2 * abs(f_net)) / (sea.density(position[:, 2]) * sea.cda))
        return np.where(f_net > 0, terminal_v, -terminal_v)


