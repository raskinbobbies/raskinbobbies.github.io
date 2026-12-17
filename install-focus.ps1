$env:TASK_FOCUS_INSTALL_APP = 'Focus'
try { Invoke-RestMethod 'https://raskinbobbies.github.io/install.ps1' | Invoke-Expression }
finally { Remove-Item Env:TASK_FOCUS_INSTALL_APP -ErrorAction SilentlyContinue }
