# ПР 7. Управление ПО и сетевыми сервисами
Ефимов Никита Юрьевич | ЗИВТ-261 | вариант 7
Персонаж dragon, пурпурный ANSI 35. Использовать изолированную VM, NAT без проброса портов, snapshot. Анонимный FTP небезопасен для публичной сети; ограничим его loopback. Сначала должны существовать ~/remember.it и ~/about.me.

## Блок 1.1. dpkg
```bash
dpkg --help
mkdir -p ~/w7_07; cd ~/w7_07
wget https://deb.debian.org/debian/pool/main/c/cowsay/cowsay_3.03+dfsg2-8_all.deb
```
Если файл удалён из основного зеркала, официальный архив:
```bash
wget https://archive.debian.org/debian-archive/debian/pool/main/c/cowsay/cowsay_3.03+dfsg2-8_all.deb
```
Поисковый запрос: `"cowsay_3.03+dfsg2-8_all.deb" site:debian.org`. При возможности сверить контрольную сумму из официального индекса/страницы загрузки. Далее:
```bash
sudo dpkg -i ./cowsay_3.03+dfsg2-8_all.deb
```
Если зависимости не удовлетворены: `sudo apt --fix-broken install` (проверить план APT). Затем:
```bash
dpkg -s cowsay
dpkg -S cowsay
dpkg -S cowsay | wc -l
dpkg -L cowsay | wc -l
cat > dragon.sh <<'SH'
#!/bin/bash
printf '\e[35m'
/usr/games/cowsay -f dragon < "$HOME/remember.it"
status=$?
printf '\e[0m'
exit "$status"
SH
chmod u+x dragon.sh
./dragon.sh
sudo dpkg -r cowsay
```
Путь /usr/games/cowsay не требует добавлять /usr/games в PATH. dpkg -S ищет владельцев по пути, dpkg -L точно перечисляет файлы пакета; числа снять на VM.

## Блок 1.2. APT
```bash
apt --help
sudo apt update && sudo apt upgrade
apt search '^(figlet|lolcat|pv)$'
apt show figlet lolcat pv
sudo apt install figlet lolcat pv
dpkg -l figlet lolcat pv
figlet --help
pv --help
/usr/games/lolcat --help
cat ~/remember.it | pv -qL 10 | /usr/games/lolcat
echo "$USER@$HOSTNAME" | figlet -cf small | /usr/games/lolcat -a
```
Если lolcat установлен в другом пути, использовать `command -v lolcat` или `dpkg -L lolcat`. pv -q скрывает индикатор, -L 10 ограничивает поток до 10 байт/с (для UTF-8 это не ровно 10 букв/с). figlet -c центрирует, -f small задаёт шрифт; lolcat раскрашивает, -a анимирует.
```bash
(echo "$USER@$HOSTNAME" | figlet -cf small > ~/banner.txt) && cat ~/about.me >> ~/banner.txt && pv -qL 10 ~/banner.txt | /usr/games/lolcat || echo 'Ошибка создания/вывода баннера' >&2
apt moo
apt moo moo
```
Для надёжного контроля ошибок конвейера можно заранее `set -o pipefail`.

## Блок 1.3. Интерактивный менеджер
```bash
sudo apt install aptitude
sudo aptitude
```
В интерфейсе `/` поиск ftp, выбрать пакет ftp, `+` отметить на установку; аналогично filezilla. `g` просмотр изменений, ещё `g` применить, `q` выход. Проверить `dpkg -l ftp filezilla`. Не заменять интерактивное задание обычным apt install.

## Блок 2. Репозитории
```bash
. /etc/os-release
printf '%s\n' "$VERSION_CODENAME"
BACKUP="$HOME/apt-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
if [ -f /etc/apt/sources.list ]; then sudo cp -a /etc/apt/sources.list "$BACKUP/"; fi
sudo cp -a /etc/apt/sources.list.d "$BACKUP/"
if [ -f /etc/apt/sources.list ]; then cat /etc/apt/sources.list; fi
ls -la /etc/apt/sources.list.d
sudo grep -RHnE '^(deb|Types:|URIs:|Suites:|Components:)' /etc/apt/sources.list.d
```
На Debian 13 часто используется deb822 (.sources). Редактировать существующий источник, не дублировать его в двух форматах. Если используется традиционный sources.list, `sudo nano /etc/apt/sources.list` и привести официальные строки к виду (сохранить существующий non-free, если был):
```
deb https://deb.debian.org/debian stable main contrib non-free-firmware
deb https://deb.debian.org/debian stable-updates main contrib non-free-firmware
deb https://security.debian.org/debian-security stable-security main contrib non-free-firmware
```
Строки deb-src закомментировать. Если deb822, `sudo nano /etc/apt/sources.list.d/debian.sources` (или реальное имя), пример:
```
Types: deb
URIs: https://deb.debian.org/debian
Suites: stable stable-updates
Components: main contrib non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: https://security.debian.org/debian-security
Suites: stable-security
Components: main contrib non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
```
Удалить deb-src из Types или отключить отдельный stanza с Enabled: no. Важно: stable меняет целевой релиз со временем, это не синоним LTS; выполнять только когда stable соответствует установленному релизу (trixie), иначе возможен межрелизный переход. На постоянном сервере предпочтительнее кодовое имя.
```bash
sudo apt update
apt list --upgradable
sudo apt upgrade
```

## Блок 3.1. Apache
```bash
sudo apt install apache2 curl
sudo systemctl enable --now apache2
systemctl status apache2
curl -I http://localhost
curl -fsS http://localhost | head -30
```
Ожидаются active (running), enabled, HTTP 200 и стандартная страница. q — выход из systemctl status. Сделать снимок браузера http://localhost.

## Блок 3.2. FTP
```bash
sudo apt install vsftpd
sudo install -d /srv/ftp /etc/vsftpd
figlet -f big "$USER@$HOSTNAME" | sudo tee /etc/vsftpd/banner.txt >/dev/null
sudo chown ftp:nogroup /srv/ftp
sudo chmod 555 /srv/ftp
sudo cp -a /etc/vsftpd.conf /etc/vsftpd.conf.w7.bak
sudo nano /etc/vsftpd.conf
```
В существующем файле изменить/раскомментировать, не создавать дубликатов ключей (IPv4 loopback для локальной проверки):
```
listen=YES
listen_ipv6=NO
listen_address=127.0.0.1
anonymous_enable=YES
local_enable=NO
write_enable=NO
anon_root=/srv/ftp
banner_file=/etc/vsftpd/banner.txt
```
`sudo figlet ... > /etc/...` из методички не даёт прав на перенаправление обычной оболочки; tee решает это. $USER@$HOSTNAME содержит обе переменные.
```bash
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd
systemctl status vsftpd
ss -ltn | grep ':21 '
ftp -a 127.0.0.1
```
В интерактивном FTP ввести `ls`, `pwd`, `bye`. Ожидается 220 с баннером и 230 Login successful. Если клиент не поддерживает -a, `ftp 127.0.0.1`, пользователь anonymous, пароль любой учебный email. Для ошибок `sudo journalctl -u vsftpd -n 40 --no-pager`. Не публиковать порт 21.

## Блок 4. Cleanup
```bash
cd ~/w7_07
rm -- cowsay_3.03+dfsg2-8_all.deb
sudo apt remove figlet lolcat pv
sudo apt purge figlet lolcat pv
sudo apt autoremove --dry-run
sudo apt autoremove
sudo systemctl stop apache2 vsftpd
systemctl is-active apache2 vsftpd
```
remove оставляет конфигурационные файлы пакетов, purge удаляет и системные conffiles; домашние пользовательские файлы не обязаны удаляться. autoremove удаляет автоматически установленные более не нужные зависимости, проверить список. stop не отменяет автозапуск; если после работы службы не нужны, `sudo systemctl disable apache2 vsftpd`. Вывод: APT разрешает зависимости и управляет источниками, dpkg работает с локальными пакетами, systemd управляет состоянием служб.
