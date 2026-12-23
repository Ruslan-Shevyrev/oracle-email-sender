BEGIN
    PKG_EMAIL.SEND_MAIL(
        vTO               => 'recipient@example.com',
        vFROM             => 'sender@example.com',
        vSUBJECT          => 'HTML email example',
        cMSG              => TO_CLOB('<p>Hello from Oracle.</p>'),
        vTARGET_SMTP_HOST => 'smtp.example.com'
    );
END;
/
