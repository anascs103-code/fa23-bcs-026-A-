$ErrorActionPreference = "Continue"
Set-Location "c:\Users\MCS\Desktop\web doctor project"

Write-Host "Waiting for Vercel login..."
for ($i = 0; $i -lt 60; $i++) {
  $who = vercel whoami 2>&1
  if ($LASTEXITCODE -eq 0 -and $who -notmatch "No existing credentials") {
    Write-Host "Logged in as: $who"
    break
  }
  Start-Sleep -Seconds 5
}

if ($LASTEXITCODE -ne 0) {
  Write-Host "Login timeout - authorize at https://vercel.com/oauth/device"
  exit 1
}

Write-Host "Linking project..."
vercel link --yes 2>&1

$vars = @{
  NEXT_PUBLIC_SUPABASE_URL      = "your-supabase-url"
  NEXT_PUBLIC_SUPABASE_ANON_KEY = "your-supabase-anon-key"
  SUPABASE_SERVICE_ROLE_KEY     = "your-supabase-service-role-key"
  JWT_SECRET                    = "your-jwt-secret"
  NEXT_PUBLIC_APP_URL           = "https://your-app-url.vercel.app"
}

foreach ($key in $vars.Keys) {
  Write-Host "Adding env: $key"
  $vars[$key] | vercel env add $key production --force 2>&1
  $vars[$key] | vercel env add $key preview --force 2>&1
}

Write-Host "Deploying..."
vercel deploy --prod --yes 2>&1
