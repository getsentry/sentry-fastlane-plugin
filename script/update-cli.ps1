# Updates the pinned Sentry CLI for getsentry/github-workflows/updater.
# The CLI's tags look like cli@4.6.0 because it shares getsentry/toolkit with other products.
param([string] $action, [string] $value)

Set-StrictMode -Version latest
$ErrorActionPreference = 'Stop'

$file = "$PSScriptRoot/../lib/fastlane/plugin/sentry/sentry-cli.json"
$tagPrefix = 'cli@'

switch ($action)
{
    'get-version'
    {
        return $tagPrefix + (Get-Content $file -Raw | ConvertFrom-Json).version
    }
    'get-repo'
    {
        return 'https://github.com/getsentry/toolkit'
    }
    'set-version'
    {
        $version = $value -replace "^$tagPrefix", ''
        $spec = Invoke-RestMethod "https://release-registry.services.sentry.io/apps/sentry/$version"
        $files = [ordered]@{}
        foreach ($name in (Get-Content $file -Raw | ConvertFrom-Json).files.PSObject.Properties.Name)
        {
            # Strict mode throws when the release has no such file
            $files[$name] = $spec.files.$name.checksums.'sha256-hex'
        }
        [ordered]@{ version = $version; files = $files } | ConvertTo-Json | Out-File $file
    }
    default
    {
        throw "Unknown action $action"
    }
}
