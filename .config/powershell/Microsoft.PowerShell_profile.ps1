Invoke-Expression (& { (zoxide init powershell | Out-String) })

Set-Alias which Get-Command

# Source profile
#set-alias sop Source-Profile
function Source-Profile {
    . $PROFILE
    #Write-Host "PowerShell profile reloaded." -ForegroundColor Green
}

# Create sop alias for Source-Profile
#New-Alias -Name sop -Value Source-Profile -Description "Source PowerShell profile"
Set-Alias -Name sop -Value Source-Profile -Description "Source PowerShell profile"

Remove-Item alias:nv -Force -ErrorAction SilentlyContinue

# Create the new alias
Set-Alias nv nvim
Set-Alias vi vim

# $PSStyle.FileInfo.Directory = "`e[34m"

Set-Alias em emacsclient

function l {eza -l -snew --icons @args } 
function .. { cd.. } 
function cuip { curl https://ipinfo.io}

Set-Alias cc claude
function ccc { claude --continue }

#Set-PSReadLineKeyHandler -Key Alt+l -Function Complete
Set-PSReadLineKeyHandler -Chord 'Alt+l' -Function Complete

# Set-Alias co codex
 function codc {codex --dangerously-bypass-approvals-and-sandbox resume --last}
 function cod {codex --dangerously-bypass-approvals-and-sandbox}

