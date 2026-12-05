$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile('scripts/build/verify-catalog-hashes.ps1', [ref]$tokens, [ref]$errors)
foreach ($e in $errors) {
    Write-Host "LINE $($e.Extent.StartLineNumber): $($e.Message)"
}
