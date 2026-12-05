$ErrorActionPreference = "Stop"

$TomcatHome  = "C:\xampp\tomcat"
$ClusterRoot = "C:\xampp\trotot-cluster"
$JavaHome    = (& java -XshowSettings:properties -version 2>&1 | Select-String "java.home =").ToString().Split("=")[1].Trim()

function Start-TomcatNode($nodeName, $httpPort) {
    $base = Join-Path $ClusterRoot $nodeName
    Write-Host "Khởi động Tomcat $nodeName trên cổng $httpPort (JAVA_HOME=$JavaHome)..." -ForegroundColor Cyan

    $cmd = "set `"JAVA_HOME=$JavaHome`" && set `"CATALINA_HOME=$TomcatHome`" && set `"CATALINA_BASE=$base`" && set `"CATALINA_OPTS=-Dtrotot.node.id=$nodeName -Xms128m -Xmx512m`" && `"$TomcatHome\bin\catalina.bat`" run"
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $cmd -WindowStyle Minimized
}

Start-TomcatNode "node1" 8081
Start-TomcatNode "node2" 8082

Write-Host "Đã gửi lệnh khởi động node1 (8081) và node2 (8082)." -ForegroundColor Green
Write-Host "Truy cập qua Apache Load Balancer: http://localhost:8080/trotot/" -ForegroundColor Yellow
Write-Host "Giám sát Apache Balancer Manager:  http://localhost:8080/balancer-manager" -ForegroundColor Yellow
