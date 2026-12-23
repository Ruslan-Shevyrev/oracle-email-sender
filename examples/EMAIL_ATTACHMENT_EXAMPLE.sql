DECLARE
    tATTACH PKG_EMAIL.attachments := PKG_EMAIL.attachments();
    bFILE   BLOB;
    rBYTES  RAW(100) := UTL_I18N.string_to_raw('Attachment contents', 'AL32UTF8');
BEGIN
    DBMS_LOB.createtemporary(bFILE, FALSE, DBMS_LOB.CALL);
    DBMS_LOB.writeappend(bFILE, UTL_RAW.length(rBYTES), rBYTES);

    tATTACH.extend;
    tATTACH(1).vATTACH_NAME := 'example.txt';
    tATTACH(1).bATTACH_CONTENT := bFILE;

    PKG_EMAIL.SEND_MAIL(
        vTO      => 'recipient@example.com',
        vFROM    => 'sender@example.com',
        vSUBJECT => 'Example',
        cMSG     => TO_CLOB('<p>Hello from Oracle.</p>'),
        vTARGET_SMTP_HOST => 'smtp.example.com',
        tATTACH  => tATTACH
    );

    DBMS_LOB.freetemporary(bFILE);
END;
/
