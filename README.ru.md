# Oracle Email

[Read in English](README.MD)

Пакет PL/SQL PKG_EMAIL отправляет письма из Oracle Database по SMTP. Он поддерживает HTML или обычный текст в CLOB, нескольких получателей и вложения в BLOB.

## Установка

Подключитесь в SQL*Plus или SQLcl к схеме владельца пакета и выполните из корня репозитория:

    @install.sql

Схеме нужен доступ через сетевой ACL Oracle к SMTP-ретранслятору, который принимает соединения без аутентификации SMTP и STARTTLS.

## Как пользоваться

Вызовите PKG_EMAIL.SEND_MAIL и передайте отправителя, получателя, тему и тело письма. Несколько адресов в vTO разделяйте запятыми. По умолчанию тело отправляется как text/html в UTF-8. Для обычного текста задайте vMESSAGE_CONTENT_TYPE со значением text/plain. Если строка тела письма длиннее 1000 символов, вставляйте перенос с помощью UTL_TCP.CRLF не реже чем через каждые 1000 символов. Необязательная коллекция tATTACH хранит имена файлов, типы содержимого и данные BLOB.

## Примеры

Перед запуском замените адреса отправителя, получателя и SMTP-сервера.

- [Отправка HTML-письма](examples/EMAIL_EXAMPLE.sql)
- [Отправка HTML-письма с текстовым вложением](examples/EMAIL_ATTACHMENT_EXAMPLE.sql)

## Author

<a href="https://github.com/Ruslan-Shevyrev">
	<img src="https://github.com/Ruslan-Shevyrev/ruslan-shevyrev/blob/main/logo/ruslan-shevyrev-logo-signature-transparent.svg" width="260" alt="Ruslan Shevyrev on GitHub">
</a>
