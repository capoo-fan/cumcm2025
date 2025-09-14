import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import os
import math

# =======================================================================
# 1. Matplotlib 全局配置 (解决中文乱码)
# =======================================================================
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
# =======================================================================

# --- 全局常量定义 ---
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
P_Fs_0 = {
    "FY1": np.array([17800.0, 0.0, 1800.0]),
    "FY2": np.array([12000.0, 1400.0, 1400.0]),
    "FY3": np.array([6000.0, -3000.0, 700.0])
}
UAV_NAMES = ["FY1", "FY2", "FY3"]
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
np.set_printoptions(precision=4, suppress=True)

# --- 1. 读取并解析数据 ---
try:
    df = pd.read_excel("14_9.xlsx")
    print("成功读取结果文件。")
except FileNotFoundError:
    print("错误：未在程序同目录下找到 '14_9.xlsx' 文件。请确保文件名正确。")
    exit()
except Exception as e:
    print(f"读取Excel文件时发生错误: {e}")
    exit()


# --- 2. 反向推算关键时间参数 ---
print("正在反向推算 t_drop 和 Δt_det...")
strategies = []
for index, row in df.iterrows():
    if pd.isna(row['无人机编号']):
        continue
    uav_name = row['无人机编号']
    p_f_0 = P_Fs_0[uav_name]
    v_f = row['无人机运动速度 (m/s)']
    theta = row['无人机运动方向']
    p_drop = np.array([row['烟幕干扰弹投放点的x坐标 (m)'], row['烟幕干扰弹投放点的y坐标 (m)'], row['烟幕干扰弹投放点的z坐标 (m)']])
    p_det = np.array([row['烟幕干扰弹起爆点的x坐标 (m)'], row['烟幕干扰弹起爆点的y坐标 (m)'], row['烟幕干扰弹起爆点的z坐标 (m)']])
    
    theta_rad = np.deg2rad(theta)
    v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
    
    t_drop = np.dot(p_drop - p_f_0, v_f_vec) / np.dot(v_f_vec, v_f_vec)
    
    # 修正dt_det的反算公式，避免开根号负数
    z_diff = p_det[2] - p_drop[2]
    if G[2] != 0 and z_diff / G[2] >= 0:
        dt_det = math.sqrt(2 * z_diff / G[2])
    else:
        dt_det = 0 # 异常情况处理

    strategies.append({
        'uav_name': uav_name, 'uav_idx': UAV_NAMES.index(uav_name),
        'v_f': v_f, 'theta': theta, 't_drop': t_drop, 'dt_det': dt_det,
        'p_drop': p_drop, 'p_det': p_det, 'v_f_vec': v_f_vec
    })

print("关键时间参数还原成功。")

# --- 3. 准备绘图数据 ---
output_dir = "Problem4_Analysis"
if not os.path.exists(output_dir): os.makedirs(output_dir)

time_vector = np.arange(0, T_IMPACT, 0.1)
m1_traj = np.array([P_M1_0 + V_M1 * t for t in time_vector])
uav_trajs, proj_trajs = [], []
for strat in strategies:
    t_det = strat['t_drop'] + strat['dt_det']
    uav_trajs.append(np.array([P_Fs_0[strat['uav_name']] + strat['v_f_vec'] * t for t in time_vector if t <= strat['t_drop']]))
    p_traj_t = np.arange(strat['t_drop'], t_det, 0.1)
    if len(p_traj_t) > 0:
        proj_trajs.append(np.array([strat['p_drop'] + strat['v_f_vec']*(t-strat['t_drop']) + 0.5*G*(t-strat['t_drop'])**2 for t in p_traj_t]))

dt_plot = 0.1
time_axis_plot = np.arange(0, T_IMPACT, dt_plot)
concealment_timeline = np.full(len(time_axis_plot), False)
for strat in strategies:
    t_start = strat['t_drop'] + strat['dt_det']
    t_end = t_start + 20.0
    for t_idx, t in enumerate(time_axis_plot):
        if t >= t_start and t < t_end:
            p_m1 = P_M1_0 + V_M1 * t
            p_c = strat['p_det'] + V_C * (t - t_start)
            vec_mt, vec_mc = P_T - p_m1, p_c - p_m1
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-6: continue
            k = np.dot(vec_mc, vec_mt) / (norm_vec_mt**2)
            if k < 0: d = np.linalg.norm(vec_mc)
            elif k > 1: d = np.linalg.norm(P_T - p_c)
            else: d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            if d <= R_C: concealment_timeline[t_idx] = True

# --- 4. 绘图 ---
print("正在生成可视化图片...")

# --- 绘制图1: 三维协同轨迹图 ---
fig3d = plt.figure(figsize=(14, 10)); ax3d = fig3d.add_subplot(111, projection='3d')
colors = plt.cm.viridis(np.linspace(0, 1, 3))
ax3d.plot(m1_traj[:,0], m1_traj[:,1], m1_traj[:,2], c='r', ls='--', label='导弹M1轨迹')
for i, strat in enumerate(strategies):
    ax3d.plot(uav_trajs[i][:,0], uav_trajs[i][:,1], uav_trajs[i][:,2], color=colors[i], label=f'无人机{strat["uav_name"]}轨迹')
    ax3d.plot(proj_trajs[i][:,0], proj_trajs[i][:,1], proj_trajs[i][:,2], color=colors[i], ls=':')
    ax3d.scatter(*strat['p_drop'], color=colors[i], marker='o', s=50, label=f'{strat["uav_name"]}投放点')
    ax3d.scatter(*strat['p_det'], color=colors[i], marker='*', s=80, label=f'{strat["uav_name"]}起爆点')
ax3d.scatter(*P_T, c='c', s=200, marker='s', label='真目标'); ax3d.scatter(*P_FT, c='k', s=200, marker='x', label='假目标')
ax3d.set_xlabel('X (m)'); ax3d.set_ylabel('Y (m)'); ax3d.set_zlabel('Z (m)'); ax3d.set_title('图1: 最优协同策略三维轨迹图')
handles, labels = ax3d.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
ax3d.legend(by_label.values(), by_label.keys())
plt.savefig(os.path.join(output_dir, "problem4_3d_trajectory.png")); plt.close(fig3d)
print(f"图1已保存至 {output_dir}/problem4_3d_trajectory.png")

# --- 绘制图2: 任务时序与遮蔽效果甘特图 ---
fig2, ax2 = plt.subplots(figsize=(15, 6))
ax2.set_xlabel('时间 (秒)'); ax2.set_title('图2: 任务时序与遮蔽效果甘特图')
y_labels = ['M1被遮蔽状态'] + UAV_NAMES
ax2.set_yticks(np.arange(len(y_labels))); ax2.set_yticklabels(y_labels)
ax2.set_ylim(-0.5, len(y_labels)-0.5); ax2.grid(True, axis='x')

# 绘制实际遮蔽区间
concealment_intervals = []
in_conceal = False
for t_idx, is_c in enumerate(concealment_timeline):
    if is_c and not in_conceal:
        start = time_axis_plot[t_idx]; in_conceal = True
    elif not is_c and in_conceal:
        end = time_axis_plot[t_idx-1]; concealment_intervals.append((start, end - start)); in_conceal = False
if in_conceal: concealment_intervals.append((start, time_axis_plot[-1] - start))
if concealment_intervals: ax2.broken_barh(concealment_intervals, (-0.4, 0.8), facecolors='green', label='M1实际被遮蔽')

# --- 【新增】绘制每一枚烟幕弹的20秒潜在有效期 ---
smoke_duration_intervals = [[] for _ in range(3)]
for strat in strategies:
    uav_idx = strat['uav_idx']
    start_time = strat['t_drop'] + strat['dt_det']
    duration = min(20.0, T_IMPACT - start_time)
    if duration > 0:
        smoke_duration_intervals[uav_idx].append((start_time, duration))

colors = plt.cm.viridis(np.linspace(0, 1, 3))
for i in range(3):
    if smoke_duration_intervals[i]:
        ax2.broken_barh(smoke_duration_intervals[i], (i + 1 - 0.3, 0.6), 
                        facecolors=colors[i], alpha=0.3)
# --- 新增结束 ---


for i, strat in enumerate(strategies):
    uav_y_pos = i + 1
    ax2.plot(strat['t_drop'], uav_y_pos, 'o', c=colors[i], markersize=8, label=f'{strat["uav_name"]}投放')
    ax2.plot(strat['t_drop'] + strat['dt_det'], uav_y_pos, '*', c=colors[i], markersize=10, label=f'{strat["uav_name"]}起爆')

# --- 【修改】更新图例以包含所有元素 ---
from matplotlib.patches import Patch
handles, labels = ax2.get_legend_handles_labels()
by_label = dict(zip(labels, handles))
legend_elements = list(by_label.values())
legend_elements.insert(0, Patch(facecolor='gray', alpha=0.3, label='烟幕弹有效期 (20s)'))
legend_elements.insert(0, Patch(facecolor='green', label='M1实际被遮蔽'))
ax2.legend(handles=legend_elements, loc='upper right')
# --- 修改结束 ---

plt.savefig(os.path.join(output_dir, "problem4_gantt_chart.png")); plt.close(fig2)
print(f"图2已保存至 {output_dir}/problem4_gantt_chart.png")

print("\n所有图片已成功生成。")
