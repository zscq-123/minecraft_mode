param(
	[switch]$SkipBuild,
	[switch]$Launch
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$mcDir = Join-Path $env:APPDATA ".minecraft"
$loaderVersion = "fabric-loader-0.19.3-1.21.11"
$installerVersion = "1.1.2"

Write-Host "== 凯尔迪亚：剑与魔法 一键启动 =="

# 1) 构建模组（如需）
if (-not $SkipBuild) {
	Write-Host "[1/4] 构建模组..."
	Push-Location (Join-Path $root "mcmod")
	try {
		& .\gradlew.bat build
		if ($LASTEXITCODE -ne 0) { throw "构建失败，请查看上方日志" }
	} finally {
		Pop-Location
	}
}

$jar = Get-ChildItem (Join-Path $root "mcmod\build\libs") -Filter "kaldea-*.jar" |
	Where-Object { $_.Name -notmatch "sources" } | Select-Object -First 1
if (-not $jar) { throw "未找到构建产物（mcmod/build/libs/kaldea-*.jar），请先构建" }

# 2) 安装 Fabric Loader（如缺失）
$profileDir = Join-Path $mcDir "versions\$loaderVersion"
if (-not (Test-Path $profileDir)) {
	Write-Host "[2/4] 未检测到 Fabric Loader，下载并安装 1.21.11 ..."
	$installer = Join-Path $env:TEMP "fabric-installer-$installerVersion.jar"
	if (-not (Test-Path $installer)) {
		Invoke-WebRequest -Uri "https://maven.fabricmc.net/net/fabricmc/fabric-installer/$installerVersion/fabric-installer-$installerVersion.jar" -OutFile $installer
	}
	& java -jar $installer client -mcversion 1.21.11 -loader 0.19.3 -dir $mcDir
	if ($LASTEXITCODE -ne 0) { throw "Fabric Loader 安装失败" }
} else {
	Write-Host "[2/4] Fabric Loader 已安装（$loaderVersion）"
}

# 3) 安装模组 jar
Write-Host "[3/4] 安装模组..."
$modsDir = Join-Path $mcDir "mods"
New-Item -ItemType Directory -Force -Path $modsDir | Out-Null
Copy-Item -LiteralPath $jar.FullName -Destination (Join-Path $modsDir $jar.Name) -Force
Write-Host "模组已安装：$modsDir\$($jar.Name)"

# 3.5) 安装 fabric-api（kaldea 依赖）
$apiName = "fabric-api-0.141.6+1.21.11.jar"
$apiDest = Join-Path $modsDir $apiName
if (-not (Test-Path $apiDest)) {
	Write-Host "[3.5/4] 下载 fabric-api ..."
	Invoke-WebRequest -Uri "https://maven.fabricmc.net/net/fabricmc/fabric-api/fabric-api/0.141.6+1.21.11/fabric-api-0.141.6+1.21.11.jar" -OutFile $apiDest
} else {
	Write-Host "[3.5/4] fabric-api 已安装"
}

# 4) 启动（可选）
if ($Launch) {
	Write-Host "[4/4] 启动 Minecraft Launcher..."
	$launcher = "C:\Program Files (x86)\Minecraft Launcher\MinecraftLauncher.exe"
	if (Test-Path $launcher) {
		Start-Process $launcher
	} else {
		Start-Process "minecraft://"
	}
} else {
	Write-Host "[4/4] 完成！打开 Minecraft Launcher，选择版本 $loaderVersion 进入游戏即可。"
}
