#!/usr/bin/env pwsh
param(
	$branch,
	$template_url = "https://github.com/KennethTrecy/origenne_template",
	$main_branch = "master"
)
git remote add template $template_url
git fetch template $branch
git checkout template/$branch
git checkout -b template--$branch
git checkout -b merged_template
git merge $main_branch --allow-unrelated-histories

if ($LastExitCode -ne 0) {
	& git status

	$answer = Read-Host -prompt "Have you fixed the conflicts? Enter 'y' to continue"
	if ($answer -eq "y") {
		& git add .
		& git commit --no-edit
	} else {
		git branch -d template--$branch merged_template
		git remote remove template
		exit 1
	}
}

git checkout $main_branch

Remove-Item setup_codebase.ps1 -Force
git add setup_codebase.ps1
git commit -m "chore: remove setup script"
Write-Output "Removed setup script."

& ./merge_from_template.ps1 $branch -main_branch $main_branch
