# Void Linux package manager shortcuts
status is-interactive; or return
type -q xbps-install; or return

abbr -a xin 'sudo xbps-install -S'
abbr -a xup 'sudo xbps-install -Su'
abbr -a xrm 'sudo xbps-remove -R'
abbr -a xcl 'sudo xbps-remove -Oo'
abbr -a xsr 'xbps-query -Rs'
abbr -a xsi 'xbps-query -RS'
abbr -a xls 'xbps-query -l'
