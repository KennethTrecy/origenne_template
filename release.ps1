#!/usr/bin/env pwsh

$name = $null
$isNameProvided = $false
$version = $null
$isVersionProvided = $false
$arguments = @($args)
for ($index = 0; $index -lt $arguments.Count; $index++) {
	$argument = "$($arguments[$index])".Trim()
	if (-not $argument -or $argument -eq "--") {
		continue
	}

	if ($argument -eq "--name") {
		$isNameProvided = $true
		$name = ""
		if ($index + 1 -lt $arguments.Count) {
			$index++
			$name = "$($arguments[$index])".Trim()
		}

		continue
	}

	if ($argument -eq "--version") {
		$isVersionProvided = $true
		$version = ""
		if ($index + 1 -lt $arguments.Count) {
			$index++
			$version = "$($arguments[$index])".Trim()
		}

		continue
	}

	if (-not $isNameProvided) {
		$isNameProvided = $true
		$name = $argument
	}
}

function Get-ProjectName {
	$package = Get-Content package.json -Raw | ConvertFrom-Json
	if ($package.name) {
		return $package.name
	}

	$remoteUrl = & git remote get-url origin 2>$null
	if ($LastExitCode -eq 0 -and $remoteUrl) {
		return ($remoteUrl.Trim() -replace "\.git$", "").Split("/")[-1]
	}

	return Split-Path -Leaf (Get-Location)
}

function Get-LastReleaseTag {
	$tag = & git describe --tags --abbrev=0 2>$null
	if ($LastExitCode -eq 0 -and $tag) {
		return $tag.Trim()
	}

	$tags = & git tag --list "v[0-9]*" --sort=-v:refname
	if ($tags) {
		return @($tags)[0].Trim()
	}

	return $null
}

function Get-ReleaseVersion($tag) {
	if (-not $tag) {
		return "0.0.0"
	}

	$version = $tag.Trim() -replace "^v", ""
	if ($version -notmatch "^\d+\.\d+\.\d+") {
		return "0.0.0"
	}

	return $Matches[0]
}

function Get-NormalizedVersion($value) {
	$normalized = "$value".Trim() -replace "^v", ""
	if ($normalized -notmatch "^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$") {
		return $null
	}

	return $normalized
}

function Get-PrereleaseName($name, $projectName, $lastTag, $isNameProvided) {
	if ($isNameProvided) {
		$resolved = "$name".Trim().TrimStart("-")
		if (-not $resolved -or $resolved -eq $projectName) {
			return $null
		}

		return $resolved
	}

	$tagPrerelease = Get-TagPrereleaseName $lastTag
	if ($tagPrerelease -and $tagPrerelease -ne $projectName) {
		return $tagPrerelease
	}

	$message = & git log --format="%s" --regexp-ignore-case --grep="^release" -n 1
	if ($LastExitCode -ne 0 -or -not $message) {
		return $null
	}

	if ($message.Trim() -notmatch "v\d+\.\d+\.\d+(?<suffix>\S*)$") {
		return $null
	}

	$suffix = $Matches["suffix"]
	if (-not $suffix.StartsWith("-")) {
		return $null
	}

	$resolved = $suffix.TrimStart("-")
	if (-not $resolved -or $resolved -eq $projectName) {
		return $null
	}

	return $resolved
}

function Get-TagPrereleaseName($tag) {
	if (-not $tag) {
		return $null
	}

	$version = $tag.Trim() -replace "^v", ""
	if ($version -notmatch "^\d+\.\d+\.\d+-(?<name>.+)$") {
		return $null
	}

	return $Matches["name"]
}

function Set-PackageVersion($version) {
	$package = Get-Content package.json -Raw
	$package = $package -replace "^\{", "{`n`t`"version`": `"$version`","
	Set-Content package.json -Value $package -NoNewline
}

function Get-NextVersion($baseVersion, $lastTag) {
	Set-PackageVersion $baseVersion

	$from = $lastTag
	if (-not $from) {
		$from = (& git rev-list --max-parents=0 HEAD | Select-Object -Last 1).Trim()
	}

	& changelogen --bump "--from=$from" --to=HEAD 2>$null | Out-Null
	$bumped = (Get-Content package.json -Raw | ConvertFrom-Json).version
	& git checkout -- package.json
	Remove-Item CHANGELOG.md -Force -ErrorAction SilentlyContinue

	return $bumped
}

$project = Get-ProjectName
$lastTag = Get-LastReleaseTag
$baseVersion = Get-ReleaseVersion $lastTag
$nextVersion = $null

if ($isVersionProvided) {
	$nextVersion = Get-NormalizedVersion $version
	if (-not $nextVersion) {
		Write-Output "Invalid version: $version."
		exit 1
	}
} else {
	$nextVersion = Get-NextVersion $baseVersion $lastTag

	if (-not $nextVersion) {
		Write-Output "Failed to compute the next version from $baseVersion."
		exit 1
	}

	if ($nextVersion -eq $baseVersion) {
		Write-Output "No changes since $lastTag."
		exit 0
	}
}

$releaseVersion = $nextVersion
if ($nextVersion -notmatch "-") {
	$prerelease = Get-PrereleaseName $name $project $lastTag $isNameProvided
	if ($prerelease) {
		$releaseVersion = "$nextVersion-$prerelease"
	}
}

$tag = "v$releaseVersion"

$from = $lastTag
if (-not $from) {
	$from = (& git rev-list --max-parents=0 HEAD | Select-Object -Last 1).Trim()
}

& changelogen "--from=$from" --to=HEAD "-r=$releaseVersion"
if ($LastExitCode -ne 0) {
	Write-Output "Failed to generate the change log."
	exit 1
}

Remove-Item CHANGELOG.md -Force -ErrorAction SilentlyContinue

if ($isVersionProvided -and (& git tag --list $tag)) {
	& git tag -d $tag | Out-Null
	if ($LastExitCode -ne 0) {
		Write-Output "Failed to remove the existing release tag $tag."
		exit 1
	}
}

& git tag -a $tag -s -m "Release of v$releaseVersion"
if ($LastExitCode -ne 0) {
	Write-Output "Failed to create the release tag $tag."
	exit 1
}

Write-Output "Released $tag."
