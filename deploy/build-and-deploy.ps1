[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$TomcatHome  = "C:\xampp\tomcat"
$SrcJava     = Join-Path $ProjectRoot "src"
$SrcWeb      = Join-Path $ProjectRoot "web"
$TargetDir   = Join-Path $ProjectRoot "target"
$ExplodedDir = Join-Path $TargetDir "trotot"
$ClassesDir  = Join-Path $ExplodedDir "WEB-INF\classes"
$WarFile     = Join-Path $TargetDir "trotot.war"

Write-Host "=== 1. Chuẩn bị thư mục build ===" -ForegroundColor Cyan
if (Test-Path $TargetDir) { Remove-Item -Recurse -Force $TargetDir }
New-Item -ItemType Directory -Force -Path $ClassesDir | Out-Null

Write-Host "=== 2. Biên dịch mã nguồn Java (Servlet 3.1 / JDK 11 target) ===" -ForegroundColor Cyan
Push-Location $ProjectRoot
$JavaFiles = Get-ChildItem -Path "src" -Recurse -Filter "*.java" | ForEach-Object {
    $_.FullName.Substring($ProjectRoot.Length + 1)
}
$Classpath = "$TomcatHome\lib\servlet-api.jar;$TomcatHome\lib\jsp-api.jar;web\WEB-INF\lib\*"

& javac -encoding UTF-8 --release 11 -cp $Classpath -d "target\trotot\WEB-INF\classes" $JavaFiles
$compileExit = $LASTEXITCODE
Pop-Location
if ($compileExit -ne 0) {
    throw "Biên dịch Java thất bại!"
}
Write-Host "Biên dịch thành công $($JavaFiles.Count) tệp Java." -ForegroundColor Green

Write-Host "=== 3. Sao chép Webapp & đóng gói trotot.war ===" -ForegroundColor Cyan
Copy-Item -Path "$SrcWeb\*" -Destination $ExplodedDir -Recurse -Force
Push-Location $ExplodedDir
& jar -cf "..\trotot.war" .
$jarExit = $LASTEXITCODE
Pop-Location
if ($jarExit -ne 0) { throw "Đóng gói WAR thất bại!" }
Write-Host "Đã tạo WAR: $WarFile" -ForegroundColor Green

Write-Host "=== 4. Chuẩn bị 2 Node Tomcat (node1:8081, node2:8082) ===" -ForegroundColor Cyan
$ClusterRoot = "C:\xampp\trotot-cluster"
$Nodes = @(
    @{ Name = "node1"; HttpPort = 8081; ShutdownPort = 8015 },
    @{ Name = "node2"; HttpPort = 8082; ShutdownPort = 8025 }
)

foreach ($node in $Nodes) {
    $Base = Join-Path $ClusterRoot $node.Name
    foreach ($sub in @("conf", "logs", "temp", "webapps", "work")) {
        New-Item -ItemType Directory -Force -Path (Join-Path $Base $sub) | Out-Null
    }
    foreach ($cfg in @("web.xml", "context.xml", "logging.properties", "catalina.properties", "tomcat-users.xml")) {
        $srcCfg = Join-Path "$TomcatHome\conf" $cfg
        if (Test-Path $srcCfg) {
            Copy-Item -Path $srcCfg -Destination (Join-Path "$Base\conf" $cfg) -Force
        }
    }

    $serverXml = @"
<?xml version="1.0" encoding="UTF-8"?>
<Server port="$($node.ShutdownPort)" shutdown="SHUTDOWN">
  <Listener className="org.apache.catalina.startup.VersionLoggerListener" />
  <Listener className="org.apache.catalina.core.AprLifecycleListener" SSLEngine="off" />
  <Listener className="org.apache.catalina.core.JreMemoryLeakPreventionListener" />
  <Listener className="org.apache.catalina.mbeans.GlobalResourcesLifecycleListener" />
  <Listener className="org.apache.catalina.core.ThreadLocalLeakPreventionListener" />
  <Service name="Catalina">
    <Connector port="$($node.HttpPort)" protocol="HTTP/1.1"
               connectionTimeout="20000"
               maxThreads="200"
               minSpareThreads="20"
               acceptCount="100"
               URIEncoding="UTF-8" />
    <Engine name="Catalina" defaultHost="localhost" jvmRoute="$($node.Name)">
      <Host name="localhost" appBase="webapps" unpackWARs="true" autoDeploy="true" />
    </Engine>
  </Service>
</Server>
"@
    [System.IO.File]::WriteAllText((Join-Path "$Base\conf" "server.xml"), $serverXml, (New-Object System.Text.UTF8Encoding $false))

    $nodeWebapp = Join-Path "$Base\webapps" "trotot"
    if (Test-Path $nodeWebapp) { Remove-Item -Recurse -Force $nodeWebapp }
    Copy-Item -Path $ExplodedDir -Destination $nodeWebapp -Recurse -Force
    Write-Host "Đã triển khai ứng dụng tới $($node.Name) (port $($node.HttpPort))" -ForegroundColor Green
}

# Đồng thời copy sang Tomcat mặc định của XAMPP
$defaultWebapp = Join-Path "$TomcatHome\webapps" "trotot"
if (Test-Path $defaultWebapp) { Remove-Item -Recurse -Force $defaultWebapp }
Copy-Item -Path $ExplodedDir -Destination $defaultWebapp -Recurse -Force
Write-Host "Hoàn tất build & deploy!" -ForegroundColor Green
