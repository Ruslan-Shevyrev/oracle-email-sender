# Send-Email-CLOB

Sending an email with the **CLOB** Message Body.

```
PROCEDURE SEND_MAIL(vTO            IN VARCHAR2,
                    vFROM          IN VARCHAR2,
                    vSUBJECT       IN VARCHAR2,
                    cMSG           IN clob,
                    vMESSAGE_CHARSET       IN varchar2 DEFAULT vCHARSET,
                    vMESSAGE_CONTENT_TYPE  IN VARCHAR2 DEFAULT vCONTENT_TYPE,
                    vTARGET_SMTP_HOST     IN VARCHAR2 DEFAULT vSMTP_HOST,
                    nTARGET_SMTP_PORT     IN NUMBER DEFAULT nSMTP_PORT,
                    tATTACH        IN attachments DEFAULT NULL);
```

:one: **vTO** - myltiple emails separate by ***comma*** **(,)**

**Example:**
```
test1@mail.com,test2@mail.com
```

:two: **cMSG** - you need to make sure that every 1000 characters you add **chr(10)||chr(13)** or **UTL_TCP.crlf**\
:warning: It's very important if you use multiple language in your ***message body***.

:three: **vMESSAGE_CHARSET** - IANA charset name for the message body, such as 'utf-8' (default) or 'windows-1251'. The subject uses UTF-8 MIME encoding.

:four: **vMESSAGE_CONTENT_TYPE** - default **'text/html'**

:five: **tATTACH** - Nested Table:

```
TYPE attach_info IS RECORD (vATTACH_NAME     VARCHAR2(40),
                            vDATA_TYPE       VARCHAR2(40) DEFAULT 'text/plain',
                            bATTACH_CONTENT  BLOB);
```

**Example:**
```
DECLARE
    attachments PKG_EMAIL.attachments:=PKG_EMAIL.attachments();
BEGIN
    attachments.extend(1);
    attachments(attachments.LAST).vATTACH_NAME:='Test1.txt';
    attachments(attachments.LAST).bATTACH_CONTENT:=/*PKG_TOOL.clob2blob('Test Message 1'); -- convert to clob to blob*/
    attachments.extend(1);
    attachments(attachments.LAST).vATTACH_NAME:='Test2.txt';
    attachments(attachments.LAST).bATTACH_CONTENT:=/*PKG_TOOL.clob2blob('Test Message 2'); -- convert to clob to blob*/

    DBADMINDATA.PKG_EMAIL.SEND_MAIL(vTO        =>'test_to@test.com',
                                    vFROM      =>'test_from@test.com',
                                    vSUBJECT   =>'test',
                                    cMSG       =>'test',
                                    tATTACH    =>attachments);
END;
```

<table>
	<tr>
		<td valign="center" width="49%"><img src="https://github.com/Ruslan-Shevyrev/Ruslan-Shevyrev/blob/main/logoRS/logo_mini.gif" title="logo"></td>
		<td valign="center" width="49%"><img src="https://github.com/Ruslan-Shevyrev/Ruslan-Shevyrev/blob/main/logoRS/logoRS_FULL.png" title="RuslanShevyrev"></td>
	</tr>
</table>