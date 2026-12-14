$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
flutter create --platforms=android,ios --org com.munzir --project-name munzir_html_app_studio .
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
flutter pub get
