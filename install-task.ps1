$env:TASK_FOCUS_INSTALL_APP = 'Task'
try { Invoke-RestMethod 'https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install.ps1' | Invoke-Expression }
finally { Remove-Item Env:TASK_FOCUS_INSTALL_APP -ErrorAction SilentlyContinue }
