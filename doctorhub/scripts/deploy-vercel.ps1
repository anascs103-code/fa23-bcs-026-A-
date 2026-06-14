$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\.."

Write-Host "Checking Vercel login..."
vercel whoami
if ($LASTEXITCODE -ne 0) {
  Write-Host "Vercel login required. Run: vercel login"
  exit 1
}

Write-Host "Linking project..."
vercel link --yes

$envVars = @{
  "NEXT_PUBLIC_SUPABASE_URL"      = "your-supabase-url"
  "NEXT_PUBLIC_SUPABASE_ANON_KEY" = "your-supabase-anon-key"
  "SUPABASE_SERVICE_ROLE_KEY"     = "your-supabase-service-role-key"
  "JWT_SECRET"                    = "your-jwt-secret"
}

foreach ($name in $envVars.Keys) {
  Write-Host "Setting env: $name"
  $envVars[$name] | vercel env add $name production --force 2>$null
  $envVars[$name] | vercel env add $name preview --force 2>$null
  $envVars[$name] | vercel env add $name development --force 2>$null
}

Write-Host "Deploying to production..."
$deployUrl = vercel deploy --prod --yes 2>&1 | Select-Object -Last 1
Write-Host "Deployed: $deployUrl"

# Update APP_URL after first deploy
if ($deployUrl -match "https://") {
  $appUrl = $deployUrl.Trim()
  Write-Host "Setting NEXT_PUBLIC_APP_URL=$appUrl"
  $appUrl | vercel env add NEXT_PUBLIC_APP_URL production --force 2>$null
  $appUrl | vercel env add NEXT_PUBLIC_APP_URL preview --force 2>$null
  vercel deploy --prod --yes
}

Write-Host "Done!"
