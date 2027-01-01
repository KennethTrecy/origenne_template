#!/usr/bin/env pwsh
param(
	$remote_template_branch,
	$local_target_branch = "master"
)

git checkout template--$remote_template_branch
git pull template $remote_template_branch
git checkout merged_template

git merge template--$remote_template_branch
if ($LastExitCode -ne 0) {
	& git status

	$answer = Read-Host -prompt "Have you fixed the conflicts? Enter 'y' to continue"
	if ($answer -eq "y") {
		& git add .
		& git commit --no-edit
	} else {
		exit 1
	}
}

git merge $local_target_branch
if ($LastExitCode -ne 0) {
	& git status

	$answer = Read-Host -prompt "Have you fixed the conflicts (currently in merged template)? Enter 'y' to continue"
	if ($answer -eq "y") {
		& git add .
		& git commit --no-edit
	} else {
		exit 1
	}
}

git checkout $local_target_branch
git checkout merged_template -- .

if ($LastExitCode -ne 0) {
	& git status

	$answer = Read-Host -prompt "Have you fixed the conflicts (currently in $local_target_branch)? Enter 'y' to continue"
	if ($answer -ne "y") {
		exit 1
	}
}

& git add .
& git commit -m "chore: update the files from template"
