Write-Host "=== TEST 1: LOGIN & GENERATE JWT TOKEN ==="
$loginBody = @{ username = 'admin'; password = 'admin123' } | ConvertTo-Json
$loginRes = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/auth/login' -Method Post -Body $loginBody -ContentType 'application/json'
$loginRes | ConvertTo-Json
$token = $loginRes.accessToken

Write-Host "`n=== TEST 2: GET EMPLOYEES WITHOUT TOKEN (EXPECT 401 CUSTOM ENTRYPOINT) ==="
try {
    Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/employees' -Method Get
} catch {
    Write-Host "Status Code:" $_.Exception.Response.StatusCode.value__
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    Write-Host "Response Body:" $reader.ReadToEnd()
}

Write-Host "`n=== TEST 3: GET EMPLOYEES WITH INVALID TOKEN (EXPECT 401 CUSTOM ENTRYPOINT) ==="
try {
    $headersInvalid = @{ Authorization = 'Bearer invalid_token_123' }
    Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/employees' -Method Get -Headers $headersInvalid
} catch {
    Write-Host "Status Code:" $_.Exception.Response.StatusCode.value__
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    Write-Host "Response Body:" $reader.ReadToEnd()
}

Write-Host "`n=== TEST 4: GET EMPLOYEES WITH VALID TOKEN (EXPECT 200 OK) ==="
$headersValid = @{ Authorization = "Bearer $token" }
$resValid = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/employees' -Method Get -Headers $headersValid
$resValid | ConvertTo-Json

Write-Host "`n=== TEST 5: CREATE EMPLOYEE WITH VALID TOKEN & UPLOAD AVATAR (EXPECT 201 CREATED) ==="
$filePath = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "avatar_test.jpg")
[System.IO.File]::WriteAllBytes($filePath, [byte[]](65..90))

$curlCmd = "curl -s -X POST http://localhost:8080/api/v1/employees -H ""Authorization: Bearer $token"" -F ""fullName=Nguyen Van A"" -F ""email=nguyenvana@gmail.com"" -F ""department=IT"" -F ""avatarFile=@$filePath"""
$createResult = cmd /c $curlCmd
Write-Host "Create Employee Result:"
Write-Host $createResult

Write-Host "`n=== TEST 6: GET ALL EMPLOYEES AGAIN TO CONFIRM SAVED DATA ==="
$resValid2 = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/employees' -Method Get -Headers $headersValid
$resValid2 | ConvertTo-Json

Remove-Item $filePath -ErrorAction SilentlyContinue
