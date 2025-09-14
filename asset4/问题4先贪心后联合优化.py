import numpy as np
import time
import math
import openpyxl
import pandas as pd

# --- 全局常量定义 ---
G = np.array([0.0, 0.0, -9.8])
V_C = np.array([0.0, 0.0, -3.0])
R_C = 10.0
P_M1_0 = np.array([20000.0, 0.0, 2000.0])
P_FT = np.array([0.0, 0.0, 0.0])
P_T = np.array([0.0, 200.0, 5.0])
P_Fs_0 = [
    np.array([17800.0, 0.0, 1800.0]),
    np.array([12000.0, 1400.0, 1400.0]),
    np.array([6000.0, -3000.0, 700.0])
]
UAV_NAMES = ["FY1", "FY2", "FY3"]
V_M1 = 300.0 * ((P_FT - P_M1_0) / np.linalg.norm(P_FT - P_M1_0))
T_IMPACT = np.linalg.norm(P_M1_0 - P_FT) / 300.0
DT_DET_MAXS = [
    math.sqrt(2 * (P_Fs_0[0][2] + R_C) / -G[2]),
    math.sqrt(2 * (P_Fs_0[1][2] + R_C) / -G[2]),
    math.sqrt(2 * (P_Fs_0[2][2] + R_C) / -G[2])
]
np.set_printoptions(precision=2, suppress=True)

def angle_to_compass(angle_deg):
    angle_deg = angle_deg % 360
    directions = {
        "东 (East)": (0, 22.5), "东北 (Northeast)": (22.5, 67.5),
        "北 (North)": (67.5, 112.5), "西北 (Northwest)": (112.5, 157.5),
        "西 (West)": (157.5, 202.5), "西南 (Southwest)": (202.5, 247.5),
        "南 (South)": (247.5, 292.5), "东南 (Southeast)": (292.5, 337.5)
    }
    for direction, (lower, upper) in directions.items():
        if lower <= angle_deg < upper:
            return direction
    return "东 (East)"

def calculate_T_total_12d(x):
    """一个接收12维向量的 calculate_T_total 版本，用于全局优化"""
    params_list = []
    params_reshaped = x.reshape(3, 4)
    for i in range(3):
        params_list.append((i, params_reshaped[i]))
    return calculate_T_total(params_list)

def calculate_T_total(strategy_list):
    """
    通用目标函数，接收一个策略列表，计算总遮蔽时间。
    strategy_list: e.g., [(uav_idx_1, params_1), (uav_idx_2, params_2), ...]
    """
    dt = 0.05
    total_time_steps = math.ceil(T_IMPACT / dt)
    is_concealed = np.full(total_time_steps, False)
    individual_times = [0.0] * 3 # 确保列表长度为3

    for uav_idx, params in strategy_list:
        _, _, t_drop, dt_det = params
        if t_drop + dt_det >= T_IMPACT:
            # 返回一个非常差的适应度，但保持数据结构一致
            return 0.0, [0.0, 0.0, 0.0]
    
    for uav_idx, params in strategy_list:
        v_f, theta, t_drop, dt_det = params
        p_f_0 = P_Fs_0[uav_idx]
        
        theta_rad = np.deg2rad(theta)
        v_f_vec = v_f * np.array([np.cos(theta_rad), np.sin(theta_rad), 0.0])
        p_drop = p_f_0 + v_f_vec * t_drop
        p_det = p_drop + v_f_vec * dt_det + 0.5 * G * dt_det**2
        
        t_start, t_end = t_drop + dt_det, t_drop + dt_det + 20.0
        start_idx, end_idx = math.floor(t_start / dt), math.ceil(t_end / dt)

        for idx in range(start_idx, min(end_idx, total_time_steps)):
            current_time = idx * dt
            p_m1 = P_M1_0 + V_M1 * current_time
            dt_prime = current_time - (t_drop + dt_det)
            p_c = p_det + V_C * dt_prime
            m, c, t_target = p_m1, p_c, P_T
            vec_mt, vec_mc = t_target - m, c - m
            norm_vec_mt = np.linalg.norm(vec_mt)
            if norm_vec_mt < 1e-6: continue
            k = np.dot(vec_mc, vec_mt) / (norm_vec_mt**2)
            if k < 0: d = np.linalg.norm(vec_mc)
            elif k > 1: d = np.linalg.norm(t_target - c)
            else: d = np.linalg.norm(np.cross(vec_mt, vec_mc)) / norm_vec_mt
            
            if d <= R_C:
                # 无论是否重叠，都为该弹的独立时长计数
                individual_times[uav_idx] += dt
                # 在总时间轴上标记，用于计算并集
                is_concealed[idx] = True

    total_time_union = np.sum(is_concealed) * dt
    return total_time_union, individual_times

def pso_optimizer(uav_idx, fixed_strategies=[], stage_name=""):
    """
    一个通用的4维粒子群优化器。
    """
    # PSO 参数
    n_particles, max_iter = 100, 300 # 增强子阶段搜索能力
    w_max, w_min, c1, c2 = 0.9, 0.4, 2.0, 2.0
    
    bounds = [(70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[uav_idx])]
    lb = np.array([b[0] for b in bounds])
    ub = np.array([b[1] for b in bounds])
    
    pos = np.random.rand(n_particles, 4) * (ub - lb) + lb
    vel = np.random.uniform(-1, 1, (n_particles, 4))
    
    pbest_pos = np.copy(pos)
    pbest_fit = np.array([calculate_T_total(fixed_strategies + [(uav_idx, p)])[0] for p in pos])
    
    best_idx = np.argmax(pbest_fit)
    gbest_pos = pbest_pos[best_idx]
    gbest_fit = pbest_fit[best_idx]

    # PSO 主循环
    for i in range(max_iter):
        w = w_max - (w_max - w_min) * (i / max_iter)
        for j in range(n_particles):
            r1, r2 = np.random.random(4), np.random.random(4)
            vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
            pos[j] = pos[j] + vel[j]
            pos[j] = np.clip(pos[j], lb, ub)
            
            current_fit, _ = calculate_T_total(fixed_strategies + [(uav_idx, pos[j])])
            if current_fit > pbest_fit[j]:
                pbest_fit[j], pbest_pos[j] = current_fit, pos[j]
        
        best_idx_iter = np.argmax(pbest_fit)
        if pbest_fit[best_idx_iter] > gbest_fit:
            gbest_fit, gbest_pos = pbest_fit[best_idx_iter], pbest_pos[best_idx_iter]
        
        if (i + 1) % 20 == 0:
            print(f"  -> {stage_name} - 迭代 {i+1}/{max_iter}: 当前最优 = {gbest_fit:.4f} 秒")

    return gbest_pos, gbest_fit

# --- 分阶段贪心优化主流程 ---
start_time = time.time()
print("分阶段贪心优化开始 (问题四)...")

# --- 阶段一：寻找“王牌主力” (Find the MVP) ---
print("\n--- 阶段一：寻找单机作战能力最强的无人机 (MVP) ---")
stage1_results = []
for i in range(3):
    print(f"正在优化无人机 {UAV_NAMES[i]} 的单机策略...")
    best_sol, best_fit = pso_optimizer(uav_idx=i, fixed_strategies=[], stage_name=f"{UAV_NAMES[i]} 单机")
    stage1_results.append({'uav_idx': i, 'sol': best_sol, 'fit': best_fit})
    print(f" -> {UAV_NAMES[i]} 最大单机贡献: {best_fit:.4f} 秒")

mvp = max(stage1_results, key=lambda x: x['fit'])
remaining_indices = [i for i in range(3) if i != mvp['uav_idx']]
print(f"\n阶段一完成: {UAV_NAMES[mvp['uav_idx']]} 是MVP, 贡献 {mvp['fit']:.4f} 秒。")

# --- 阶段二：寻找“最佳搭档” (Find the Best Partner) ---
print("\n--- 阶段二：为MVP寻找最佳搭档 ---")
stage2_results = []
fixed_mvp = [(mvp['uav_idx'], mvp['sol'])]
for i in remaining_indices:
    print(f"正在优化 {UAV_NAMES[i]} 与MVP的协同策略...")
    best_sol, best_fit = pso_optimizer(uav_idx=i, fixed_strategies=fixed_mvp, stage_name=f"MVP + {UAV_NAMES[i]}")
    stage2_results.append({'uav_idx': i, 'sol': best_sol, 'fit': best_fit})
    print(f" -> MVP + {UAV_NAMES[i]} 最大协同时间: {best_fit:.4f} 秒")
    
partner = max(stage2_results, key=lambda x: x['fit'])
final_idx = [i for i in remaining_indices if i != partner['uav_idx']][0]
print(f"\n阶段二完成: {UAV_NAMES[partner['uav_idx']]} 是最佳搭档, 组合贡献 {partner['fit']:.4f} 秒。")

# --- 阶段三：寻找“最佳补位” (Find the Final Support) ---
print("\n--- 阶段三：为二人组寻找最终补位 ---")
fixed_duo = [(mvp['uav_idx'], mvp['sol']), (partner['uav_idx'], partner['sol'])]
print(f"正在优化 {UAV_NAMES[final_idx]} 的补位策略...")
final_sol, final_fit = pso_optimizer(uav_idx=final_idx, fixed_strategies=fixed_duo, stage_name="最终补位")
print(f"\n阶段三完成: 最终三人协同时间为 {final_fit:.4f} 秒。")

# --- 组装贪心算法的初步结果 ---
greedy_strategies = [None] * 3
greedy_strategies[mvp['uav_idx']] = mvp['sol']
greedy_strategies[partner['uav_idx']] = partner['sol']
greedy_strategies[final_idx] = final_sol
greedy_solution_12d = np.concatenate(greedy_strategies)

# =======================================================================
# --- 【新增】阶段四：最终联合优化 (Final Joint Optimization) ---
# =======================================================================
print("\n--- 阶段四：以贪心结果为种子进行最终联合优化 ---")
n_particles, max_iter = 100, 200 # 使用较短的迭代进行“打磨”
w_max, w_min, c1, c2 = 0.9, 0.4, 2.0, 2.0
bounds_12d = [
    (70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[0]),
    (70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[1]),
    (70, 140), (0, 360), (0, T_IMPACT), (0, DT_DET_MAXS[2]),
]
lb_12d = np.array([b[0] for b in bounds_12d])
ub_12d = np.array([b[1] for b in bounds_12d])

# 初始化种群，并将贪心解作为第一个粒子
pos = np.random.rand(n_particles, 12) * (ub_12d - lb_12d) + lb_12d
pos[0] = greedy_solution_12d
vel = np.random.uniform(-1, 1, (n_particles, 12))

pbest_pos = np.copy(pos)
pbest_fit = np.array([calculate_T_total_12d(p)[0] for p in pos])

best_idx = np.argmax(pbest_fit)
gbest_pos = pbest_pos[best_idx]
gbest_fit = pbest_fit[best_idx]

for i in range(max_iter):
    w = w_max - (w_max - w_min) * (i / max_iter)
    for j in range(n_particles):
        r1, r2 = np.random.random(12), np.random.random(12)
        vel[j] = w * vel[j] + c1 * r1 * (pbest_pos[j] - pos[j]) + c2 * r2 * (gbest_pos - pos[j])
        pos[j] = pos[j] + vel[j]
        pos[j] = np.clip(pos[j], lb_12d, ub_12d)
        current_fit, _ = calculate_T_total_12d(pos[j])
        if current_fit > pbest_fit[j]:
            pbest_fit[j], pbest_pos[j] = current_fit, pos[j]
    best_idx_iter = np.argmax(pbest_fit)
    if pbest_fit[best_idx_iter] > gbest_fit:
        gbest_fit, gbest_pos = pbest_fit[best_idx_iter], pbest_pos[best_idx_iter]
    print(f"  -> 联合优化 - 迭代 {i+1}/{max_iter}: 当前最优 = {gbest_fit:.4f} 秒")
# =======================================================================

# --- 组装并输出最终结果 ---
final_strategies_12d = gbest_pos
end_time = time.time()
print("\n混合优化完成！")
print(f"总耗时: {end_time - start_time:.2f} 秒")
print("-" * 50)

_, gbest_individual_fits = calculate_T_total_12d(final_strategies_12d)
params_opt = final_strategies_12d.reshape(3, 4)
results_data = []

print("找到的最优协同策略为:")
for i in range(3):
    v_f_opt, theta_opt, t_drop_opt, dt_det_opt = params_opt[i]
    p_f_0_opt = P_Fs_0[i]
    theta_rad_opt = np.deg2rad(theta_opt)
    direction_vector = np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt)])
    compass_direction = angle_to_compass(theta_opt)
    v_f_vec_opt = v_f_opt * np.array([np.cos(theta_rad_opt), np.sin(theta_rad_opt), 0.0])
    p_drop_opt = p_f_0_opt + v_f_vec_opt * t_drop_opt
    p_det_opt = p_drop_opt + v_f_vec_opt * dt_det_opt + 0.5 * G * dt_det_opt**2
    t_det_opt = t_drop_opt + dt_det_opt

    print(f"\n--- 无人机 {UAV_NAMES[i]} ---")
    print(f"  - 飞行速度: {v_f_opt:.4f} m/s")
    print(f"  - 飞行方向 (角度): {theta_opt:.4f} 度 ({compass_direction})")
    print(f"  - 关键时间点:")
    print(f"    - 投放时刻: {t_drop_opt:.4f} 秒")
    print(f"    - 起爆延迟: {dt_det_opt:.4f} 秒")
    print(f"    - 爆炸时刻: {t_det_opt:.4f} 秒")
    print(f"  - 独立有效遮蔽时长: {gbest_individual_fits[i]:.4f} 秒")
    print(f"  - 关键点坐标:")
    print(f"    - 投放点: [{ '   '.join([f'{coord:.2f}' for coord in p_drop_opt]) }]")
    print(f"    - 起爆点: [{ '   '.join([f'{coord:.2f}' for coord in p_det_opt]) }]")
    
    results_data.append({
        "无人机编号": UAV_NAMES[i], "无人机运动方向": theta_opt,
        "无人机运动速度 (m/s)": v_f_opt,
        "烟幕干扰弹投放点的x坐标 (m)": p_drop_opt[0],
        "烟幕干扰弹投放点的y坐标 (m)": p_drop_opt[1],
        "烟幕干扰弹投放点的z坐标 (m)": p_drop_opt[2],
        "烟幕干扰弹起爆点的x坐标 (m)": p_det_opt[0],
        "烟幕干扰弹起爆点的y坐标 (m)": p_det_opt[1],
        "烟幕干扰弹起爆点的z坐标 (m)": p_det_opt[2],
        "有效干扰时长 (s)": gbest_individual_fits[i]
    })

print("-" * 50)
print(f"对应的最长有效遮蔽时长 (并集) 为: {gbest_fit:.4f} 秒")

# --- 写入Excel文件 ---
try:
    workbook = openpyxl.load_workbook("result2.xlsx")
    sheet = workbook.active
    for i in range(len(results_data)):
        row_to_write = i + 2
        sheet.cell(row=row_to_write, column=2, value=results_data[i]["无人机运动方向"])
        sheet.cell(row=row_to_write, column=3, value=results_data[i]["无人机运动速度 (m/s)"])
        sheet.cell(row=row_to_write, column=4, value=results_data[i]["烟幕干扰弹投放点的x坐标 (m)"])
        sheet.cell(row=row_to_write, column=5, value=results_data[i]["烟幕干扰弹投放点的y坐标 (m)"])
        sheet.cell(row=row_to_write, column=6, value=results_data[i]["烟幕干扰弹投放点的z坐标 (m)"])
        sheet.cell(row=row_to_write, column=7, value=results_data[i]["烟幕干扰弹起爆点的x坐标 (m)"])
        sheet.cell(row=row_to_write, column=8, value=results_data[i]["烟幕干扰弹起爆点的y坐标 (m)"])
        sheet.cell(row=row_to_write, column=9, value=results_data[i]["烟幕干扰弹起爆点的z坐标 (m)"])
        sheet.cell(row=row_to_write, column=10, value=results_data[i]["有效干扰时长 (s)"])
    output_filename = "result2_filled.xlsx"
    workbook.save(output_filename)
    print("-" * 50)
    print(f"结果已成功写入到 {output_filename} 文件中，并保留了原有格式。")
except FileNotFoundError:
    print("-" * 50)
    print("错误：未在程序同目录下找到 result2.xlsx 文件。")
except ImportError:
    print("-" * 50)
    print("错误：需要安装 openpyxl 和 pandas 库才能执行此操作。")
except Exception as e:
    print("-" * 50)
    print(f"写入Excel时发生错误: {e}")
