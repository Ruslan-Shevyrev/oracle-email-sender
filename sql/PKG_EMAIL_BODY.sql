CREATE OR REPLACE PACKAGE BODY PKG_EMAIL
AS

PROCEDURE SEND_MAIL(vTO						IN VARCHAR2,
					vFROM					IN VARCHAR2,
					vSUBJECT				IN VARCHAR2,
					cMSG					IN clob,
					vMESSAGE_CHARSET		IN varchar2 DEFAULT vCHARSET,
					vMESSAGE_CONTENT_TYPE	IN VARCHAR2 DEFAULT vCONTENT_TYPE,
					vTARGET_SMTP_HOST		IN VARCHAR2 DEFAULT vSMTP_HOST,
					nTARGET_SMTP_PORT		IN NUMBER DEFAULT nSMTP_PORT,
					tATTACH					IN attachments DEFAULT NULL)
AS
	rMAIL_CONN	UTL_SMTP.connection;
	vBOUNDARY	VARCHAR2(50) := '----=*#abc1234321cba#*=';
	nOFFSET		NUMBER := 1;
	nAMOUNT		binary_integer := 1024;
	nSTEP		PLS_INTEGER := 57;
	vBUFFER		VARCHAR2(4000);
BEGIN
	rMAIL_CONN := UTL_SMTP.open_connection(vTARGET_SMTP_HOST, nTARGET_SMTP_PORT);
	UTL_SMTP.helo(rMAIL_CONN, vTARGET_SMTP_HOST);
	UTL_SMTP.mail(rMAIL_CONN, vFROM);

	FOR rRECIPIENT IN (SELECT LEVEL AS id, 
							REGEXP_SUBSTR(vTO, '[^,]+', 1, LEVEL) AS TO_EMAIL_NAME 
						FROM DUAL
						CONNECT BY REGEXP_SUBSTR(vTO, '[^,]+', 1, LEVEL) IS NOT NULL) 
	LOOP
		utl_smtp.Rcpt(rMAIL_CONN, rRECIPIENT.TO_EMAIL_NAME);
	END LOOP;

	UTL_SMTP.open_data(rMAIL_CONN);

	UTL_SMTP.write_data(rMAIL_CONN, 'Date: ' || TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS') || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'To: ' || vTO || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'From: ' || vFROM || UTL_TCP.crlf);
	UTL_SMTP.write_raw_data(rMAIL_CONN, utl_raw.cast_to_raw('Subject: ' || vSUBJECT || UTL_TCP.crlf));

	UTL_SMTP.write_data(rMAIL_CONN, 'Reply-To: ' || vFROM || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'MIME-Version: 1.0' || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'Content-Type: multipart/mixed; boundary="' || vBOUNDARY || '"' || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, UTL_TCP.crlf);

	UTL_SMTP.write_data(rMAIL_CONN, '--' || vBOUNDARY || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'Content-Type: '||vMESSAGE_CONTENT_TYPE||'; charset="'||vMESSAGE_CHARSET||'"' || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'Content-Transfer-Encoding: quoted-printable' || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, UTL_TCP.crlf);

	IF cMSG IS NOT NULL THEN
		LOOP
			BEGIN
				dbms_lob.READ(cMSG, nAMOUNT, nOFFSET, vBUFFER);
				nOFFSET := nOFFSET + nAMOUNT;
				utl_smtp.write_raw_data(rMAIL_CONN, utl_encode.quoted_printable_encode(utl_raw.cast_to_raw(convert(vBUFFER, 'utf8'))));
			EXCEPTION WHEN no_data_found THEN
				EXIT;
			END;
		END LOOP;
		UTL_SMTP.write_data(rMAIL_CONN, UTL_TCP.crlf || UTL_TCP.crlf);
	END IF;

	IF tATTACH IS NOT NULL THEN
		FOR nATTACH_INDEX IN tATTACH.FIRST .. tATTACH.LAST
		LOOP

			UTL_SMTP.write_data(rMAIL_CONN, '--' || vBOUNDARY || UTL_TCP.crlf);
			UTL_SMTP.write_data(rMAIL_CONN, 'Content-Type: ' || tATTACH(nATTACH_INDEX).vDATA_TYPE || '; name="' || tATTACH(nATTACH_INDEX).vATTACH_NAME || '"' || UTL_TCP.crlf);
			UTL_SMTP.write_data(rMAIL_CONN, 'Content-Transfer-Encoding: base64' || UTL_TCP.crlf);
			UTL_SMTP.write_data(rMAIL_CONN, 'Content-Disposition: attachment; filename="' || tATTACH(nATTACH_INDEX).vATTACH_NAME || '"' || UTL_TCP.crlf || UTL_TCP.crlf);

			FOR nCHUNK_INDEX IN 0 .. TRUNC((DBMS_LOB.getlength(tATTACH(nATTACH_INDEX).bATTACH_CONTENT) - 1 )/nSTEP) LOOP
				UTL_SMTP.write_data(rMAIL_CONN, UTL_RAW.cast_to_varchar2(UTL_ENCODE.base64_encode(DBMS_LOB.substr(tATTACH(nATTACH_INDEX).bATTACH_CONTENT, nSTEP, nCHUNK_INDEX * nSTEP + 1))) || UTL_TCP.crlf);
			END LOOP;
		END LOOP;
	END IF;

	UTL_SMTP.write_data(rMAIL_CONN, '--' || vBOUNDARY || '--' || UTL_TCP.crlf);
	UTL_SMTP.close_data(rMAIL_CONN);
	UTL_SMTP.quit(rMAIL_CONN);
END SEND_MAIL;

END PKG_EMAIL;