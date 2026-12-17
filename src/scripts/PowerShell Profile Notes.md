# PowerShell Profile Notes

Think if your PowerShell profile like a Linux .bashrc file

To access/edit run: `notepad $PROFILE`

## .inputrc Equivalent

if you're familiar with `.inputrc` you can get the rough equivalent to what we have in `/src/wsl/.inputrc` by adding this to your Profile.

```
# Up/Down arrows search history based on current input
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# Tab displays available completions
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
```
