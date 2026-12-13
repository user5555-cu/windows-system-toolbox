@echo off
chcp 936 >nul <nul
title 系统工具箱 v2.0
color a

:: ============================================================
::  管理员权限自检（多数功能需要管理员权限）
:: ============================================================
net session >nul 2>&1
if errorlevel 1 (
    echo.
    echo  本工具箱的多数功能需要管理员权限运行。
    echo  正在请求管理员权限，请在弹窗中点击“是”...
    echo.
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" >nul 2>&1
    exit /b
)

:: ============================================================
::  主菜单
:: ============================================================
:menu
cls
echo.
echo ========================================
echo             系统工具箱 v1.0
echo ========================================
echo.
echo   [1] 磁盘清理工具
echo   [2] 系统信息与维护
echo   [3] 网络工具
echo   [4] 系统管理
echo   [5] 常用工具快捷入口
echo   [A] 关于
echo   [0] 退出
echo.
echo ========================================
set "choice="
set /p choice=请选择要执行的操作：
if /i "%choice%"=="1" goto menu_clean
if /i "%choice%"=="2" goto menu_sys
if /i "%choice%"=="3" goto menu_net
if /i "%choice%"=="4" goto menu_admin
if /i "%choice%"=="5" goto menu_tools
if /i "%choice%"=="A" goto about
if /i "%choice%"=="0" goto exit
echo 无效输入，请重新选择！
timeout /t 2 >nul
goto menu

:: ============================================================
::  一、磁盘清理工具箱
:: ============================================================
:menu_clean
cls
echo.
echo ========================================
echo            磁盘清理工具箱
echo ========================================
echo.
echo   [1] 清理系统临时文件
echo   [2] 清理用户临时文件
echo   [3] 清理回收站
echo   [4] 清理预读文件
echo   [5] 清理浏览器缓存（Chrome/Edge/IE）
echo   [6] 清理Windows更新缓存
echo   [7] 一键全选清理（推荐）
echo   [8] 查看C盘空间使用情况
echo   [9] 打开系统自带磁盘清理工具
echo   [B] 清理Windows旧版本更新备份（不可回退）
echo   [C] 清理WinSxS冗余文件（谨慎使用）
echo   [0] 返回主菜单
echo.
echo ========================================
set "choice="
set /p choice=请选择要执行的操作：
if /i "%choice%"=="1" goto clean_temp
if /i "%choice%"=="2" goto clean_user_temp
if /i "%choice%"=="3" goto clean_recycle
if /i "%choice%"=="4" goto clean_prefetch
if /i "%choice%"=="5" goto clean_browser
if /i "%choice%"=="6" goto clean_wu
if /i "%choice%"=="7" goto clean_all
if /i "%choice%"=="8" goto show_space
if /i "%choice%"=="9" goto disk_cleanup
if /i "%choice%"=="B" goto cle_win_updata_back
if /i "%choice%"=="C" goto cle_winsxs_Component
if /i "%choice%"=="0" goto menu
echo 无效输入，请重新选择！
timeout /t 2 >nul
goto menu_clean

:clean_temp
echo.
echo [清理] 系统临时文件...
call :do_clean_temp
echo [OK] 系统临时文件已清理
timeout /t 2 >nul
goto menu_clean

:do_clean_temp
del /f /q /s "%systemdrive%\Windows\Temp\*.*" >nul 2>&1
for /d %%D in ("%systemdrive%\Windows\Temp\*") do rd /s /q "%%D" >nul 2>&1
exit /b

:clean_user_temp
echo.
echo [清理] 用户临时文件...
call :do_clean_user_temp
echo [OK] 用户临时文件已清理
timeout /t 2 >nul
goto menu_clean

:do_clean_user_temp
del /f /q /s "%tmp%\*.*" >nul 2>&1
del /f /q /s "%temp%\*.*" >nul 2>&1
exit /b

:clean_recycle
echo.
echo [清理] 回收站...
call :do_clean_recycle
echo [OK] 回收站已清空
timeout /t 2 >nul
goto menu_clean

:do_clean_recycle
for /d %%D in ("%systemdrive%\$Recycle.Bin\*") do rd /s /q "%%D" >nul 2>&1
exit /b

:clean_prefetch
echo.
echo [清理] 预读文件...
call :do_clean_prefetch
echo [OK] 预读文件已清理
timeout /t 2 >nul
goto menu_clean

:do_clean_prefetch
del /f /q /s "%systemdrive%\Windows\Prefetch\*.*" >nul 2>&1
exit /b

:clean_browser
echo.
echo [清理] 浏览器缓存...
call :do_clean_browser
timeout /t 2 >nul
goto menu_clean

:do_clean_browser
if exist "%userprofile%\AppData\Local\Google\Chrome\User Data\Default\Cache\" (
    del /f /q /s "%userprofile%\AppData\Local\Google\Chrome\User Data\Default\Cache\*.*" >nul 2>&1
    echo [OK] Chrome缓存已清理
)
if exist "%userprofile%\AppData\Local\Microsoft\Edge\User Data\Default\Cache\" (
    del /f /q /s "%userprofile%\AppData\Local\Microsoft\Edge\User Data\Default\Cache\*.*" >nul 2>&1
    echo [OK] Edge缓存已清理
)
if exist "%userprofile%\AppData\Local\Microsoft\Windows\INetCache\" (
    del /f /q /s "%userprofile%\AppData\Local\Microsoft\Windows\INetCache\*.*" >nul 2>&1
    echo [OK] IE缓存已清理
)
exit /b

:clean_wu
echo.
echo [清理] Windows更新缓存...
call :do_clean_wu
echo [OK] Windows更新缓存已清理
timeout /t 2 >nul
goto menu_clean

:do_clean_wu
del /f /q /s "%systemdrive%\Windows\SoftwareDistribution\Download\*.*" >nul 2>&1
exit /b

:clean_all
echo.
echo ========================================
echo     开始一键全清理...
echo ========================================
call :do_clean_temp
call :do_clean_user_temp
call :do_clean_recycle
call :do_clean_prefetch
call :do_clean_browser
call :do_clean_wu
echo.
echo 提示：[B]旧版本更新备份 与 [C]WinSxS 清理属于高风险操作，
echo       未包含在一键清理中，请在子菜单中单独执行。
echo ========================================
echo         所有清理项目已完成！
echo ========================================
call :show_space_body
pause
goto menu_clean

:show_space
call :show_space_body
pause
goto menu_clean

:show_space_body
echo.
echo ========================================
echo         C盘空间使用情况
echo ========================================
powershell -NoProfile -Command "Write-Host '正在获取磁盘信息...' -ForegroundColor Yellow; $drive = Get-PSDrive C; $free = [math]::Round($drive.Free/1GB,2); $used = [math]::Round($drive.Used/1GB,2); $total = $free + $used; Write-Host '总大小: ' -NoNewline; Write-Host ($total.ToString() + ' GB') -ForegroundColor Cyan; Write-Host '已使用: ' -NoNewline; Write-Host ($used.ToString() + ' GB') -ForegroundColor Yellow; Write-Host '剩余: ' -NoNewline; Write-Host ($free.ToString() + ' GB') -ForegroundColor Green; if($free -lt 10){Write-Host '[警告] 剩余空间不足10GB，建议立即清理！' -ForegroundColor Red}"
echo ========================================
exit /b

:disk_cleanup
echo.
echo [启动] 系统磁盘清理工具...
start "" cleanmgr /d C:
echo 清理工具已启动，请在弹出的窗口中操作。
timeout /t 3 >nul
goto menu_clean

:cle_win_updata_back
echo.
echo 警告：清理 Windows 旧版本更新备份后将无法回退以前的版本。
echo 按任意键继续，或关闭窗口取消。
pause >nul
Dism /online /Cleanup-Image /StartComponentCleanup /ResetBase
echo.
echo 清理 Windows 旧版本更新备份完成。
pause
goto menu_clean

:cle_winsxs_Component
echo.
echo 警告：清理 WinSxS 冗余文件后将无法卸载已安装的更新。
echo 按任意键继续，或关闭窗口取消。
pause >nul
echo.
echo [1/2] 正在分析组件存储...
Dism /online /Cleanup-Image /AnalyzeComponentStore
echo.
echo [2/2] 正在清理冗余组件...
Dism /online /Cleanup-Image /StartComponentCleanup
echo.
echo 清理 WinSxS 冗余文件完成。
pause
goto menu_clean

:: ============================================================
::  二、系统信息与维护
:: ============================================================
:menu_sys
cls
echo.
echo ========================================
echo            系统信息与维护
echo ========================================
echo.
echo   [1] 查看系统详细信息
echo   [2] 查看已安装的更新补丁
echo   [3] 系统文件完整性检查（sfc /scannow）
echo   [4] 修复系统映像（DISM /RestoreHealth）
echo   [5] 磁盘错误检查（chkdsk C:）
echo   [6] 创建系统还原点
echo   [7] 查看所有磁盘分区使用情况
echo   [8] 查看系统运行时间
echo   [9] 查看系统环境变量
echo   [0] 返回主菜单
echo.
echo ========================================
set "choice="
set /p choice=请选择要执行的操作：
if /i "%choice%"=="1" goto sys_info
if /i "%choice%"=="2" goto sys_hotfix
if /i "%choice%"=="3" goto sys_sfc
if /i "%choice%"=="4" goto sys_dism
if /i "%choice%"=="5" goto sys_chkdsk
if /i "%choice%"=="6" goto sys_restorepoint
if /i "%choice%"=="7" goto sys_diskinfo
if /i "%choice%"=="8" goto sys_uptime
if /i "%choice%"=="9" goto sys_env
if /i "%choice%"=="0" goto menu
echo 无效输入，请重新选择！
timeout /t 2 >nul
goto menu_sys

:sys_info
cls
echo.
echo 正在收集系统信息，请稍候...
echo ========================================
systeminfo
echo ========================================
pause
goto menu_sys

:sys_hotfix
cls
echo.
echo ========================================
echo        已安装的更新补丁
echo ========================================
powershell -NoProfile -Command "Get-HotFix | Sort-Object InstalledOn -Descending | Format-Table -AutoSize"
pause
goto menu_sys

:sys_sfc
cls
echo.
echo 正在检查系统文件完整性，可能需要数分钟到数十分钟，请耐心等待...
echo.
sfc /scannow
echo.
echo 检查结束。
pause
goto menu_sys

:sys_dism
cls
echo.
echo 正在修复系统映像，可能需要较长时间，请保持网络畅通...
echo.
Dism /online /Cleanup-Image /RestoreHealth
echo.
echo 修复结束。
pause
goto menu_sys

:sys_chkdsk
cls
echo.
echo 注意：chkdsk 检查 C 盘（系统盘）通常需要在重启后执行。
set "yn="
set /p yn=是否继续？(Y/N)：
if /i not "%yn%"=="Y" goto menu_sys
chkdsk C: /f
echo.
pause
goto menu_sys

:sys_restorepoint
cls
echo.
echo 正在创建系统还原点，请稍候...
powershell -NoProfile -Command "try { Checkpoint-Computer -Description 'System Toolbox Restore Point' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; exit 0 } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
if errorlevel 1 (
    echo.
    echo [失败] 创建还原点失败。
    echo        请确认已开启“系统保护”，且 24 小时内未创建过还原点。
) else (
    echo.
    echo [OK] 系统还原点创建成功。
)
pause
goto menu_sys

:sys_diskinfo
cls
echo.
echo ========================================
echo          磁盘分区使用情况
echo ========================================
powershell -NoProfile -Command "Get-Volume | Where-Object {$_.DriveLetter} | Select-Object DriveLetter,FileSystemLabel,FileSystem,@{n='总容量(GB)';e={[math]::Round($_.Size/1GB,2)}},@{n='剩余(GB)';e={[math]::Round($_.SizeRemaining/1GB,2)}} | Format-Table -AutoSize"
echo ========================================
pause
goto menu_sys

:sys_uptime
cls
echo.
echo ========================================
echo            系统运行时间
echo ========================================
powershell -NoProfile -Command "$os = Get-CimInstance Win32_OperatingSystem; $t = (Get-Date) - $os.LastBootUpTime; Write-Host ('上次开机时间: ' + $os.LastBootUpTime) -ForegroundColor Cyan; Write-Host ('已连续运行  : ' + [math]::Floor($t.TotalDays) + ' 天 ' + $t.Hours + ' 小时 ' + $t.Minutes + ' 分钟') -ForegroundColor Green"
echo ========================================
pause
goto menu_sys

:sys_env
cls
echo.
echo ========================================
echo            系统环境变量
echo ========================================
set
echo ========================================
pause
goto menu_sys

:: ============================================================
::  三、网络工具
:: ============================================================
:menu_net
cls
echo.
echo ========================================
echo               网络工具
echo ========================================
echo.
echo   [1] 查看完整网络配置（ipconfig /all）
echo   [2] 查看本机 IP 地址（简洁）
echo   [3] 刷新 DNS 缓存
echo   [4] 测试网络连通性（ping）
echo   [5] 查看活动连接与端口（netstat -ano）
echo   [6] 查看路由表
echo   [7] 重置网络堆栈（Winsock / TCP-IP）
echo   [8] 打开网络连接设置
echo   [9] 与时间服务器同步
echo   [0] 返回主菜单
echo.
echo ========================================
set "choice="
set /p choice=请选择要执行的操作：
if /i "%choice%"=="1" goto net_ipconfig
if /i "%choice%"=="2" goto net_ip
if /i "%choice%"=="3" goto net_flushdns
if /i "%choice%"=="4" goto net_ping
if /i "%choice%"=="5" goto net_stat
if /i "%choice%"=="6" goto net_route
if /i "%choice%"=="7" goto net_reset
if /i "%choice%"=="8" goto net_conn
if /i "%choice%"=="9" goto net_time
if /i "%choice%"=="0" goto menu
echo 无效输入，请重新选择！
timeout /t 2 >nul
goto menu_net

:net_ipconfig
cls
echo.
ipconfig /all
pause
goto menu_net

:net_ip
cls
echo.
ipconfig | findstr /i "IPv4 IPv6 网关 Gateway"
echo.
pause
goto menu_net

:net_flushdns
cls
echo.
echo 正在刷新 DNS 缓存...
ipconfig /flushdns
echo.
echo [OK] DNS 缓存已刷新。
pause
goto menu_net

:net_ping
cls
echo.
set "host="
set /p host=请输入要测试的域名或 IP（直接回车取消）：
if not defined host goto menu_net
set "host=%host:"=%"
if not defined host goto menu_net
echo.
ping -n 4 "%host%"
echo.
pause
goto menu_net

:net_stat
cls
echo.
echo 正在列出活动连接与端口（Ctrl+C 可中断）...
echo.
netstat -ano
pause
goto menu_net

:net_route
cls
echo.
route print
pause
goto menu_net

:net_reset
cls
echo.
echo 警告：将重置 Winsock 与 TCP/IP 配置，建议重置完成后重启电脑。
pause
echo.
echo 正在重置 Winsock...
netsh winsock reset
echo.
echo 正在重置 TCP/IP...
netsh int ip reset
echo.
echo 正在刷新 DNS 缓存...
ipconfig /flushdns
echo.
echo [OK] 网络堆栈已重置，请重启电脑使配置生效。
pause
goto menu_net

:net_conn
start "" control ncpa.cpl
goto menu_net

:net_time
cls
echo.
echo 正在同步系统时间...
net start w32time >nul 2>&1
w32tm /resync
echo.
pause
goto menu_net

:: ============================================================
::  四、系统管理
:: ============================================================
:menu_admin
cls
echo.
echo ========================================
echo               系统管理
echo ========================================
echo.
echo   [1] 查看进程列表
echo   [2] 结束指定进程
echo   [3] 查看开机启动项
echo   [4] 打开服务管理器（services.msc）
echo   [5] 打开系统配置（msconfig）
echo   [6] 打开设备管理器
echo   [7] 打开程序和功能（卸载程序）
echo   [8] 打开任务管理器
echo   [9] 查看本地用户账户
echo   [0] 返回主菜单
echo.
echo ========================================
set "choice="
set /p choice=请选择要执行的操作：
if /i "%choice%"=="1" goto adm_tasklist
if /i "%choice%"=="2" goto adm_kill
if /i "%choice%"=="3" goto adm_startup
if /i "%choice%"=="4" goto adm_services
if /i "%choice%"=="5" goto adm_msconfig
if /i "%choice%"=="6" goto adm_devmgmt
if /i "%choice%"=="7" goto adm_appwiz
if /i "%choice%"=="8" goto adm_taskmgr
if /i "%choice%"=="9" goto adm_users
if /i "%choice%"=="0" goto menu
echo 无效输入，请重新选择！
timeout /t 2 >nul
goto menu_admin

:adm_tasklist
cls
echo.
echo 正在读取进程列表...
echo.
tasklist
echo.
pause
goto menu_admin

:adm_kill
cls
echo.
echo 注意：结束系统关键进程可能导致蓝屏或重启，请谨慎操作！
echo.
set "pname="
set /p pname=请输入要结束的进程名（如 notepad.exe，直接回车取消）：
if not defined pname goto menu_admin
set "pname=%pname:"=%"
if not defined pname goto menu_admin
if not "%pname%"=="%pname:*=%" (
    echo.
    echo [错误] 不允许使用通配符 *。
    pause
    goto menu_admin
)
if not "%pname%"=="%pname:?=%" (
    echo.
    echo [错误] 不允许使用通配符 ?。
    pause
    goto menu_admin
)
echo.
taskkill /f /im "%pname%"
echo.
pause
goto menu_admin

:adm_startup
cls
echo.
echo ========================================
echo              开机启动项
echo ========================================
powershell -NoProfile -Command "Get-CimInstance Win32_StartupCommand | Select-Object Name,Command,Location | Format-Table -AutoSize -Wrap"
pause
goto menu_admin

:adm_services
start "" services.msc
goto menu_admin

:adm_msconfig
start "" msconfig
goto menu_admin

:adm_devmgmt
start "" devmgmt.msc
goto menu_admin

:adm_appwiz
start "" appwiz.cpl
goto menu_admin

:adm_taskmgr
start "" taskmgr
goto menu_admin

:adm_users
cls
echo.
echo ========================================
echo              本地用户账户
echo ========================================
net user
echo ========================================
pause
goto menu_admin

:: ============================================================
::  五、常用工具快捷入口
:: ============================================================
:menu_tools
cls
echo.
echo ========================================
echo            常用工具快捷入口
echo ========================================
echo.
echo   [1] 控制面板
echo   [2] 记事本
echo   [3] 计算器
echo   [4] 画图
echo   [5] 注册表编辑器
echo   [6] 任务计划程序
echo   [7] 命令提示符
echo   [8] 事件查看器
echo   [9] 打开 hosts 文件所在目录
echo   [0] 返回主菜单
echo.
echo ========================================
set "choice="
set /p choice=请选择要执行的操作：
if /i "%choice%"=="1" goto tool_ctrl
if /i "%choice%"=="2" goto tool_notepad
if /i "%choice%"=="3" goto tool_calc
if /i "%choice%"=="4" goto tool_mspaint
if /i "%choice%"=="5" goto tool_regedit
if /i "%choice%"=="6" goto tool_taskschd
if /i "%choice%"=="7" goto tool_cmd
if /i "%choice%"=="8" goto tool_eventvwr
if /i "%choice%"=="9" goto tool_hosts
if /i "%choice%"=="0" goto menu
echo 无效输入，请重新选择！
timeout /t 2 >nul
goto menu_tools

:tool_ctrl
start "" control
goto menu_tools

:tool_notepad
start "" notepad
goto menu_tools

:tool_calc
start "" calc
goto menu_tools

:tool_mspaint
start "" mspaint
goto menu_tools

:tool_regedit
start "" regedit
goto menu_tools

:tool_taskschd
start "" taskschd.msc
goto menu_tools

:tool_cmd
start "" cmd
goto menu_tools

:tool_eventvwr
start "" eventvwr.msc
goto menu_tools

:tool_hosts
start "" "%systemroot%\System32\drivers\etc"
goto menu_tools

:: ============================================================
::  关于 / 退出
:: ============================================================
:about
cls
echo.
echo ========================================
echo                 系统工具箱 v1.0
echo ========================================
echo.
echo  功能模块：
echo    - 磁盘清理     临时文件 / 回收站 / 浏览器 / 更新缓存
echo    - 系统维护     系统信息 / SFC / DISM / 还原点 / 磁盘检查
echo    - 网络工具     IP 查询 / DNS 刷新 / 端口查看 / 网络重置
echo    - 系统管理     进程 / 启动项 / 服务 / 设备 / 用户
echo    - 快捷入口     控制面板 / 注册表 / 事件查看器 等
echo.
echo  提示：本工具多数功能需要管理员权限；
echo        标有“不可回退”“谨慎使用”的项目请务必确认后再执行。
echo.
echo ========================================
pause
goto menu

:exit
cls
echo.
echo 感谢使用系统工具箱！
timeout /t 2 >nul
exit
