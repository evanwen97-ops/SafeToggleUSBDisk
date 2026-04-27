Add-Type -AssemblyName System.Windows.Forms

# 扫描 USB 磁盘
$usbDisks = Get-Disk | Where-Object { $_.BusType -eq 'USB' }

if (-not $usbDisks) {
    # 加上 [void] 吞掉返回值
    [void][System.Windows.Forms.MessageBox]::Show('No external USB disks detected.', 'Info', 0, 48)
    exit
}

# 格式化输出数据
$displayData = $usbDisks | Select-Object `
    @{Name='DiskNum'; Expression={$_.Number}}, `
    @{Name='Name'; Expression={$_.FriendlyName}}, `
    @{Name='Status'; Expression={if ($_.IsOffline) { 'OFFLINE (Hidden)' } else { 'ONLINE (Active)' }}}

# 呼出图形化选择窗口
$selected = $displayData | Out-GridView -Title 'Select USB Drive to Toggle (Offline <-> Online)' -PassThru

if (-not $selected) { exit }

# 执行联机/脱机逻辑
foreach ($disk in $selected) {
    if ($disk.Status -match 'OFFLINE') {
        $script = "select disk $($disk.DiskNum)`nonline disk"
        $script | diskpart | Out-Null
        # 加上 [void] 吞掉返回值
        [void][System.Windows.Forms.MessageBox]::Show("$($disk.Name) is now ONLINE and ready to use!", 'Success', 0, 64)
    } else {
        $script = "select disk $($disk.DiskNum)`noffline disk"
        $script | diskpart | Out-Null
        # 加上 [void] 吞掉返回值
        [void][System.Windows.Forms.MessageBox]::Show("$($disk.Name) is now OFFLINE! It is completely disconnected. SAFE TO UNPLUG.", 'Safe to Remove', 0, 64)
    }
}