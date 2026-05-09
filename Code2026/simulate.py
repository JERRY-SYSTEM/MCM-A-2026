import numpy as np
import polars as pl
from powermodel import PowerModel

class SimulateReality:
    def __init__(self, t_hours=1, t_step=10):
        """
        初始化模拟
        t_hours: 小时数
        t_step: 时间步长
        """
        self.t_step = t_step
        self.time_point = np.arange(0, t_hours * 3600, t_step, dtype=int)
        # 屏幕
        self.screen_on = np.full_like(self.time_point, 0, dtype=float)
        self.screen_b = np.full_like(self.time_point, 0, dtype=float)
        self.screen_alp = np.full_like(self.time_point, 0, dtype=float)
        # wifi打开状态
        self.wifi_on = np.full_like(self.time_point, 0, dtype=float)
        # wifi传输速率
        self.wifi_r = np.full_like(self.time_point, 0, dtype=float)
        # 移动数据
        self.lte_on = np.full_like(self.time_point, 0, dtype=float)
        self.lte_rdl = np.full_like(self.time_point, 0, dtype=float)
        self.lte_rul = np.full_like(self.time_point, 0, dtype=float)
        # 传感器
        self.gps = np.full_like(self.time_point, 0, dtype=float)
        self.audio = np.full_like(self.time_point, 0, dtype=float)
        # CPU
        self.cpu = np.full_like(self.time_point, 0, dtype=float)
        # 后台进程
        self.back = np.full_like(self.time_point, 0, dtype=float)

    def soc_next(self, t, power: PowerModel) -> tuple[float, float, float, float, float, float, float]:
        """
        前向欧拉法
        """
        # 获取当前时间各组件功耗
        P_screen = power.screen_power(self.screen_on[t], self.screen_b[t], self.screen_alp[t])
        P_wifi = power.wifi_power(self.wifi_on[t], self.wifi_r[t])
        P_lte = power.lte_power(self.t_step, self.lte_on[t], self.lte_rdl[t], self.lte_rul[t])
        P_gps = power.gps_power(self.gps[t])
        P_audio = power.audio_power(self.audio[t])
        P_cpu = power.cpu_power(self.cpu[t])
        P_back = power.back_power(self.back[t])

        P_total = P_screen + P_wifi + P_lte + P_gps + P_audio + P_cpu + P_back
        return P_total, P_screen, P_wifi, P_lte, P_gps, P_audio, P_cpu, P_back

    def start_simulate(self, power: PowerModel, battery, soc_init=1.0) -> pl.DataFrame:
        """
        开始模拟
        """
        soc = [soc_init]
        wh = [battery.capacity_ah * battery.v_f]
        wh_consume_screen = []
        wh_consume_wifi = []
        wh_consume_lte = []
        wh_consume_gps = []
        wh_consume_audio = []
        wh_consume_cpu = []
        wh_consume_back = []
        for i in range(len(self.time_point)):
            dWh, dWh_screen, dWh_wifi, dWh_lte, dWh_gps, dWh_audio, dWh_cpu, dWh_back = self.soc_next(self.time_point[i] // self.t_step, power)
            dWh = dWh * self.t_step / 3600
            wh.append(wh[-1] - dWh)
            wh_consume_screen.append(dWh_screen * self.t_step / 3600)
            wh_consume_wifi.append(dWh_wifi * self.t_step / 3600)
            wh_consume_lte.append(dWh_lte * self.t_step / 3600)
            wh_consume_gps.append(dWh_gps * self.t_step / 3600)
            wh_consume_audio.append(dWh_audio * self.t_step / 3600)
            wh_consume_cpu.append(dWh_cpu * self.t_step / 3600)
            wh_consume_back.append(dWh_back * self.t_step / 3600)
            soc.append(soc[-1] - dWh / (battery.capacity_ah * battery.v_f))
            if soc[-1]<=0:
                remain = len(self.time_point[i:])-1
                soc += [0]*remain
                wh += [0]*remain
                wh_consume_screen += [0]*remain
                wh_consume_wifi += [0]*remain
                wh_consume_lte += [0]*remain
                wh_consume_gps += [0]*remain
                wh_consume_audio += [0]*remain
                wh_consume_cpu += [0]*remain
                wh_consume_back += [0]*remain
                break
        df = pl.from_dict({
            'time': self.time_point,
            'soc': soc[:-1],
            'energy': wh[:-1],
            'screen': wh_consume_screen,
            'wifi': wh_consume_wifi,
            'lte': wh_consume_lte,
            'gps': wh_consume_gps,
            'audio': wh_consume_audio,
            'cpu': wh_consume_cpu,
            'back': wh_consume_back,
            })
        return df

    def start_simulate_dyn_v(self, power: PowerModel, battery, soc_init=1.0) -> pl.DataFrame:
        """
        开始模拟
        """
        soc = [soc_init]
        wh = [battery.capacity_ah * battery.v(soc[-1])]
        wh_consume_screen = []
        wh_consume_wifi = []
        wh_consume_lte = []
        wh_consume_gps = []
        wh_consume_audio = []
        wh_consume_cpu = []
        wh_consume_back = []
        for i in range(len(self.time_point)):
            dWh, dWh_screen, dWh_wifi, dWh_lte, dWh_gps, dWh_audio, dWh_cpu, dWh_back = self.soc_next(self.time_point[i] // self.t_step, power)
            dWh = dWh * self.t_step / 3600
            wh.append(wh[-1] - dWh)
            wh_consume_screen.append(dWh_screen * self.t_step / 3600)
            wh_consume_wifi.append(dWh_wifi * self.t_step / 3600)
            wh_consume_lte.append(dWh_lte * self.t_step / 3600)
            wh_consume_gps.append(dWh_gps * self.t_step / 3600)
            wh_consume_audio.append(dWh_audio * self.t_step / 3600)
            wh_consume_cpu.append(dWh_cpu * self.t_step / 3600)
            wh_consume_back.append(dWh_back * self.t_step / 3600)
            soc.append(soc[-1] - dWh / (battery.capacity_ah * battery.v(soc[-1])))
            if soc[-1]<=0:
                remain = len(self.time_point[i:])-1
                soc += [0]*remain
                wh += [0]*remain
                wh_consume_screen += [0]*remain
                wh_consume_wifi += [0]*remain
                wh_consume_lte += [0]*remain
                wh_consume_gps += [0]*remain
                wh_consume_audio += [0]*remain
                wh_consume_cpu += [0]*remain
                wh_consume_back += [0]*remain
                break
        df = pl.from_dict({
            'time': self.time_point,
            'soc': soc[:-1],
            'energy': wh[:-1],
            'screen': wh_consume_screen,
            'wifi': wh_consume_wifi,
            'lte': wh_consume_lte,
            'gps': wh_consume_gps,
            'audio': wh_consume_audio,
            'cpu': wh_consume_cpu,
            'back': wh_consume_back,
            })
        return df
