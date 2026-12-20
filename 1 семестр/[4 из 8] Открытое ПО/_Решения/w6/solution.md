# ПР 6. Управление пользователями и группами
Ефимов Никита Юрьевич | ЗИВТ-261 | вариант 7
USER1=hawk_eye, USER2=black_widow, GROUP=superheroes. Только учебная VM, snapshot, обычный аккаунт с sudo. Перед созданием убедиться, что имена и /home/share не заняты. Пароли учебные, вводить интерактивно.

## Блок 1
```bash
whoami
id
who
getent passwd
getent passwd | grep '^root:'
getent passwd | grep -vE ':/bin/bash$' | wc -l
cat /etc/shells
```
UID и GID зависят от установки; число не-bash аккаунтов по условию не равно точному числу запрещённых интерактивных входов: есть другие shells.

## Блок 2
```bash
getent passwd hawk_eye black_widow
getent group superheroes
ls -ld /home/share
sudo adduser hawk_eye
```
Установить учебный пароль, имя Hawk Eye, остальные поля при отсутствии оставить пустыми. Если записи уже существуют, не продолжать до проверки.
```bash
sudo useradd -m -s /bin/bash black_widow
sudo passwd black_widow
sudo usermod -c 'Black Widow' -e 2026-12-31 black_widow
sudo chage -l black_widow
sudo usermod -L hawk_eye
sudo passwd -S hawk_eye
su - hawk_eye
```
Последняя команда из обычного пользователя должна отказать. Если выполняете работу после 31.12.2026, выберите будущую дату для срока действия black_widow.
```bash
sudo usermod -U hawk_eye
sudo passwd -S hawk_eye
su - hawk_eye
whoami
exit
```
L — заблокирован пароль, P — пароль установлен; это не завершает существующие сессии.

## Блок 3
```bash
sudo groupadd superheroes
sudo usermod -aG superheroes hawk_eye
sudo usermod -aG superheroes black_widow
groups hawk_eye
groups black_widow
id hawk_eye
id black_widow
getent group superheroes
```
Новые группы действуют при следующем входе, -a сохраняет другие дополнительные группы.

## Блок 4
```bash
cat /etc/passwd
cat /etc/group
grep -E '^(hawk_eye|black_widow):' /etc/passwd
grep -E '^(hawk_eye|black_widow|superheroes):' /etc/group
sudo awk -F: '$1=="hawk_eye" || $1=="black_widow" {split($2,a,"$"); print $1, "hash ID:", a[2]}' /etc/shadow
sudo awk -F: '$2 ~ /^[!*]/ {print $1}' /etc/shadow | wc -l
```
passwd: имя, поле пароля x, UID, GID, GECOS, home, shell. group: имя, пароль, GID, члены. shadow: хеш и параметры срока действия; $y$ — yescrypt (типично современный Debian), $6$ — SHA-512 crypt, $5$ — SHA-256 crypt. Фактический ID проверить, хеши в отчёт не включать. ! или * в начале поля пароля означают невозможность парольной аутентификации.

## Блок 5
```bash
sudo mkdir /home/share
sudo chgrp superheroes /home/share
sudo chmod 2775 /home/share
sudo touch /home/share/ez.chat.txt
sudo chgrp superheroes /home/share/ez.chat.txt
sudo chmod 664 /home/share/ez.chat.txt
ls -ld /home/share
ls -l /home/share
```
Окно 1:
```bash
sudo tail -f /home/share/ez.chat.txt
```
Окно 2:
```bash
su - hawk_eye
id
cd /home/share
umask 022
echo "$USER:-> Привет, Black Widow!" >> ez.chat.txt
touch "$USER.txt"
echo 'Сообщение Hawk Eye' > "$USER.txt"
```
Окно 3:
```bash
su - black_widow
id
cd /home/share
umask 022
echo "$USER:-> Привет, Hawk Eye!" >> ez.chat.txt
touch "$USER.txt"
echo 'Сообщение Black Widow' > "$USER.txt"
cat hawk_eye.txt
echo 'Проверка записи' >> hawk_eye.txt
```
Окно 2 после создания второго файла:
```bash
ls -l
cat black_widow.txt
echo 'Проверка записи' >> black_widow.txt
chmod g+w hawk_eye.txt
```
Окно 3:
```bash
echo 'Теперь запись разрешена группе' >> hawk_eye.txt
chmod g+w black_widow.txt
```
Окно 2:
```bash
echo 'Ответ' >> black_widow.txt
```
В отдельном терминале основного аккаунта (не sudo):
```bash
id
cat /home/share/hawk_eye.txt /home/share/black_widow.txt
echo 'Проверка' >> /home/share/hawk_eye.txt
```
SGID наследует группу superheroes; при umask 022 файлы 644, читать могут все, писать владелец. После g+w (664) оба члена группы могут дописывать; основной аккаунт вне группы читает, но не пишет. 2775 позволяет группе создавать и удалять имена файлов в каталоге независимо от режима файла. Чат работает потому, что файл заранее 664. Скриншоты всех трёх окон. Ctrl+C в окне 1, exit в окнах 2 и 3.

## Блок 6
```bash
who
ps -u hawk_eye
ps -u black_widow
```
Если остались процессы только учебных аккаунтов, завершить их по PID (`sudo kill PID`), закрыть сеансы; проверить снова.
```bash
sudo deluser --remove-home hawk_eye
sudo deluser --remove-home black_widow
sudo delgroup superheroes
ls -la /home/share
sudo rm -r -- /home/share
grep -E '^(hawk_eye|black_widow):' /etc/passwd
grep -E '^(hawk_eye|black_widow|superheroes):' /etc/group
id hawk_eye
id black_widow
getent group superheroes
ls -ld /home/hawk_eye /home/black_widow /home/share
```
Ожидаются пустые результаты grep/getent и ошибки отсутствия пользователей/каталогов. Бонус в исходнике не обязателен и обрывается на фразе «Создайте нового пользователя»; при желании `sudo adduser practice_bonus`, затем `sudo deluser --remove-home practice_bonus`.
