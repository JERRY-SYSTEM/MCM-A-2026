import numpy as np

class PowerModel:
    def __init__(self):
        # 尾部效应
        self.x_curr = 0
        # cpu频率
        self.cpu_freq = 2

    def screen_power(self, screen_on: int, brightness: float|np.ndarray, alp: float|np.ndarray) -> float|np.ndarray:
        """
        计算屏幕功耗
        screen_on: 屏幕开关状态
        brightness: 亮度
        content: 内容因子
        论文：Power Consumption Analysis in LCD and AMOLED Display Technologies for Mobile Devices
        """
        return 0.0262435 + screen_on * ((0.299227 - 0.0262435) + 0.940897 * brightness * alp)

    def wifi_power(self, wifi_on: int, r: float|np.ndarray) -> float|np.ndarray:
        """
        计算Wi-Fi功耗
        wifi_on: Wi-Fi开关状态
        r: 瞬时数据率bit/s
        """
        r *= 8e6
        return wifi_on * (0.3053 + 1.31e-8 * r)

    def lte_power(self, dt, lte_on: int, r_dl: float|np.ndarray, r_ul: float|np.ndarray) -> float|np.ndarray:
        """
        计算LTE功耗
        lte_on: LTE开关状态
        r_dl: 瞬时下载数据率bit/s
        r_ul: 瞬时上传数据率bit/s
        """
        # MB单位转bit
        r_dl *= 8e6
        r_ul *= 8e6
        # 计算尾部功耗
        tao=1.0
        a = np.exp(-dt / tao)
        b = tao * (1.0 / tao) * (1.0 - a)
        if r_dl+r_ul<80e3:
            self.x_curr = a * self.x_curr
        else:
            self.x_curr = a * self.x_curr + b
        return lte_on * (0.1 + 2e-8 * r_dl + 6e-8 * r_ul + 0.6 * self.x_curr)

    def gps_power(self, gps: int) -> float:
        """
        GPS功耗模型
        """
        return 0.2 * gps

    def audio_power(self, audio: int) -> float:
        """
        扬声器功耗模型
        """
        return audio * 0.5

    def cpu_power(self, usage: float) -> float:
        """
        计算CPU功耗
        usage: CPU使用率
        """
        if usage>0.8:
            self.cpu_freq = min(self.cpu_freq+1,3)
        elif usage<0.4:
            self.cpu_freq = max(self.cpu_freq-1,1)
        match self.cpu_freq:
            case 1:
                return 0.085 + 0.145 * usage
            case 2:
                return 0.1 + 0.440 * usage
            case 3:
                return 0.12 + 0.880 * usage

    def back_power(self, app_processes: int) -> float:
        """
        其余后台功耗(硬件+软件)
        """
        return 9e-3 + app_processes * 39.42e-3

from scipy.stats import truncnorm
def random_normal_with_limit(mean: float, std: float, size: int, max: float, min: float) -> np.ndarray:
    return truncnorm.rvs((min - mean)/std, (max - mean)/std, loc=mean, scale=std, size=size)