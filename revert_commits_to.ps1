#!/usr/bin/env pwsh
param($mode)

function Find-LicenseCommit($message, $fallbackHash) {
	$found = & git log --format="%H" --grep=$message -n 1
	if ($LastExitCode -eq 0 -and $found) {
		return $found.Trim()
	}

	return $fallbackHash
}

function Restore-License($licenseCommit) {
	& git checkout $licenseCommit -- LICENSE
	if ($LastExitCode -ne 0) {
		Write-Output "Failed to restore LICENSE from $licenseCommit."
		exit 1
	}

	& git add LICENSE
	& git commit -m "chore(license): restore MIT license"
	Write-Output "Restored the MIT license."
}

if ($mode -eq "strict" -or $mode -eq "remove") {
	$licenseCommit = Find-LicenseCommit "Create LICENSE" "c5357529070afae83efaa4f12b0758badfc880ab4d327aeec3d6f448d7a89463"
	Restore-License $licenseCommit
}

if ($mode -eq "remove") {
	& git rm LICENSE
	if ($LastExitCode -ne 0) {
		Write-Output "Failed to remove LICENSE."
		exit 1
	}

	& git commit -m "chore(license): remove license"
	Write-Output "Removed the license."
}

if ($mode -eq "retain") {
	Write-Output "License will be retained."
}

if ($mode -ne "strict" -and $mode -ne "remove" -and $mode -ne "retain") {
	Write-Output "Usage: ./revert_commits_to.ps1 [strict|remove|retain]"
	exit 1
}

Remove-Item revert_commits_to.ps1 -Force
git add revert_commits_to.ps1
git commit -m "chore: remove reverse script"
Write-Output "Removed reverse script."
