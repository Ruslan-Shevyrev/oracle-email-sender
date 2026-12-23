# Oracle Email

[Читать на русском](README.ru.md)

The PKG_EMAIL PL/SQL package sends email from Oracle Database via SMTP. It supports HTML or plain-text CLOB bodies, multiple recipients, and BLOB attachments.

## Install

Connect in SQL*Plus or SQLcl as the package owner and run this from the repository root.

    @install.sql

The database schema needs network ACL access to an SMTP relay that accepts connections without SMTP authentication or STARTTLS.

## How to use

Call PKG_EMAIL.SEND_MAIL with sender, recipient, subject, and body. Separate multiple addresses in vTO with commas. The default body type is text/html and the default charset is UTF-8. Set vMESSAGE_CONTENT_TYPE to text/plain for plain text. For body lines longer than 1000 characters, insert a line break using UTL_TCP.CRLF at least every 1000 characters. The optional tATTACH collection holds filenames, content types, and BLOB data.

## Examples

Replace the example addresses and SMTP host before running either script.

- [Send an HTML email](examples/EMAIL_EXAMPLE.sql)
- [Send an HTML email with a text attachment](examples/EMAIL_ATTACHMENT_EXAMPLE.sql)

## Author

<a href="https://github.com/Ruslan-Shevyrev">
	<img src="https://github.com/Ruslan-Shevyrev/ruslan-shevyrev/blob/main/logo/ruslan-shevyrev-logo-signature-transparent.svg" width="260" alt="Ruslan Shevyrev on GitHub">
</a>
