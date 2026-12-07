[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

$TomcatHome  = "C:\xampp\tomcat"
$ClusterRoot = "C:\xampp\trotot-cluster"

# Tự động tìm JAVA_HOME an toàn (không bị lỗi stderr trong PowerShell 5.1)
$JavaHome = $env:JAVA_HOME
if (-not $JavaHome -or -not (Test-Path "$JavaHome\bin\java.exe")) {
    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $line = (cmd /c "java -XshowSettings:properties -version 2>&1" | Select-String "java.home =") | Select-Object -First 1
    $ErrorActionPreference = $prevPref
    if ($line) {
        $JavaHome = $line.ToString().Split("=")[1].Trim()
    }
}
if (-not $JavaHome -or -not (Test-Path "$JavaHome\bin\java.exe")) {
    throw "Không tìm thấy JDK/JAVA_HOME. Vui lòng cài Java 11+ hoặc thiết lập biến môi trường JAVA_HOME."
}

if (-not (Test-Path "$ClusterRoot\node1\conf\server.xml") -or -not (Test-Path "$ClusterRoot\node2\conf\server.xml")) {
    Write-Host "Chưa thấy thư mục cluster, đang chạy build-and-deploy.ps1..." -ForegroundColor Yellow
    & (Join-Path $PSScriptRoot "build-and-deploy.ps1")
}

function Start-TomcatNode($nodeName, $httpPort) {
    $base = Join-Path $ClusterRoot $nodeName
    $listening = Get-NetTCPConnection -LocalPort $httpPort -State Listen -ErrorAction SilentlyContinue
    if ($listening) {
        Write-Host "Tomcat $nodeName đã chạy sẵn trên cổng $httpPort." -ForegroundColor Yellow
        return
    }
    Write-Host "Khởi động Tomcat $nodeName trên cổng $httpPort (JAVA_HOME=$JavaHome)..." -ForegroundColor Cyan

    $cmd = "set `"JAVA_HOME=$JavaHome`" && set `"CATALINA_HOME=$TomcatHome`" && set `"CATALINA_BASE=$base`" && set `"CATALINA_OPTS=-Dtrotot.node.id=$nodeName -Xms128m -Xmx512m`" && `"$TomcatHome\bin\catalina.bat`" run"
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $cmd -WindowStyle Minimized
}

Start-TomcatNode "node1" 8081
Start-TomcatNode "node2" 8082

Write-Host "Đang chờ các node Tomcat khởi động..." -ForegroundColor Gray
Start-Sleep -Seconds 4

Write-Host "Đã khởi động node1 (8081) và node2 (8082)." -ForegroundColor Green
Write-Host "Truy cập qua Apache Load Balancer: http://localhost:8080/trotot/" -ForegroundColor Yellow
Write-Host "Giám sát Apache Balancer Manager:  http://localhost:8080/balancer-manager" -ForegroundColor Yellow
