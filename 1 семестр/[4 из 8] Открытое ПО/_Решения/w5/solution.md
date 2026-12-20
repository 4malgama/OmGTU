# ПР 5. Управление правами доступа и расширенными атрибутами
Ефимов Никита Юрьевич | ЗИВТ-261 | вариант 7
Выполнять из обычной учётной записи, в VM на ext4. Нужны файлы greeting и remember.it из ПР 4. Команды с ожидаемым отказом не считать ошибками решения.

## 1–8. Права файла
```bash
mkdir ~/accessrights
cd ~/accessrights
cat > hello.sh <<'SH'
#!/bin/bash
printf '\e[1;31m'
cat ~/greeting
printf '\e[0m'
SH
chmod 644 hello.sh
ls -l hello.sh
./hello.sh
chmod u+x hello.sh
./hello.sh
chmod 000 hello.sh
ls -l hello.sh
cat hello.sh
./hello.sh
sudo chown root:root hello.sh
printf 'test\n' >> hello.sh
ls -l hello.sh
sudo chown "$USER:$(id -gn)" hello.sh
chmod 744 hello.sh
./hello.sh
```
644 не разрешает запуск, 744 разрешает владельцу. 000 запрещает обычному пользователю чтение и выполнение. chown меняет владельца и группу, chgrp — только группу. После возврата прав/владельца скрипт снова запускается. Не проверяйте отказ из-под root.

## 9–13. Права каталогов и специальные биты
```bash
cd ~
chmod 111 ~/accessrights
ls -l ~/accessrights
cat ~/accessrights/hello.sh
chmod 755 ~/accessrights
stat /usr/bin/passwd /tmp
```
Для перечисления имён нужен r, для прохода по известному пути — x. При 111 ls не может перечислить содержимое, но cat известного файла работает при разрешении r у файла. passwd обычно 4755 (-rwsr-xr-x), SUID даёт эффективный UID владельца при запуске бинарника; /tmp обычно 1777, sticky bit защищает файлы от удаления/переименования другими пользователями (кроме владельца каталога, файла и привилегированных).

## 14–20. Immutable
```bash
cd ~/accessrights
cp ~/remember.it .
sudo chattr +i remember.it
lsattr remember.it
rm remember.it
printf 'test\n' >> remember.it
sudo chattr -i remember.it
rm remember.it
```
При +i оба изменения запрещены, даже root не может напрямую изменить файл, пока не снят атрибут. Если chattr возвращает Operation not supported, использовать учебный диск ext4, а не общую папку VM.

## 21–23. Umask и очистка
```bash
export VARNUM=07
OLD_UMASK=$(umask)
umask 077
mkdir "w5_$USER"
touch "w5_$VARNUM.txt"
stat -c '%a %n' "w5_$USER" "w5_$VARNUM.txt"
umask "$OLD_UMASK"
cd ~
ls -la ~/accessrights
rm -r -- ~/accessrights
exit
```
Ожидается 700 для каталога и 600 для файла (777 и 666 минус маска 077). Скриншоты сделать до очистки. Вывод: DAC, SUID, sticky bit, immutable и umask действуют на разных уровнях контроля доступа.
