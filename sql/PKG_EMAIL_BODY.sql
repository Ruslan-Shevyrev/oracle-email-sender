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
	rMAIL_CONN			UTL_SMTP.connection;
	nCONNECTION_OPEN 	NUMBER := 0;
	nDATA_OPEN 			NUMBER := 0;
	vBOUNDARY			VARCHAR2(50) := '----=*#abc1234321cba#*=';
	nOFFSET				NUMBER := 1;
	nAMOUNT				binary_integer := 1024;
	nSTEP				NUMBER := 57;
	nATTACH_INDEX		NUMBER;
	vBUFFER				VARCHAR2(4000);
	vORACLE_CHARSET		VARCHAR2(128);
	nSUBJECT_OFFSET		NUMBER := 1;
	vSUBJECT_CHUNK		VARCHAR2(36 CHAR);
BEGIN
	IF vMESSAGE_CHARSET IS NULL OR NOT REGEXP_LIKE(vMESSAGE_CHARSET, '^[A-Za-z0-9][A-Za-z0-9._-]*$') THEN
		RAISE_APPLICATION_ERROR(-20001, 'Expected an IANA message charset name');
	END IF;

	IF LOWER(vMESSAGE_CHARSET) = 'utf-8' THEN
		vORACLE_CHARSET := 'AL32UTF8';
	ELSE
		vORACLE_CHARSET := UTL_I18N.MAP_CHARSET(
			UPPER(vMESSAGE_CHARSET), UTL_I18N.GENERIC_CONTEXT, UTL_I18N.IANA_TO_ORACLE);
	END IF;

	IF vORACLE_CHARSET IS NULL THEN
		RAISE_APPLICATION_ERROR(-20001, 'Unsupported IANA message charset: ' || vMESSAGE_CHARSET);
	END IF;


	rMAIL_CONN := UTL_SMTP.open_connection(vTARGET_SMTP_HOST, nTARGET_SMTP_PORT);
	nCONNECTION_OPEN := 1;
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
	nDATA_OPEN := 1;

	UTL_SMTP.write_data(rMAIL_CONN, 'Date: ' || TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS') || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'To: ' || vTO || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'From: ' || vFROM || UTL_TCP.crlf);
	UTL_SMTP.write_data(rMAIL_CONN, 'Subject: ');
	-- Nine complete Unicode characters fit in an RFC 2047 word even at four bytes each.
	WHILE nSUBJECT_OFFSET <= LENGTHC(vSUBJECT) LOOP
		IF nSUBJECT_OFFSET > 1 THEN
			UTL_SMTP.write_data(rMAIL_CONN, UTL_TCP.crlf || ' ');
		END IF;

		vSUBJECT_CHUNK := SUBSTRC(vSUBJECT, nSUBJECT_OFFSET, 9);
		UTL_SMTP.write_data(rMAIL_CONN, '=?UTF-8?B?' ||
			UTL_RAW.cast_to_varchar2(UTL_ENCODE.base64_encode(
				UTL_I18N.string_to_raw(vSUBJECT_CHUNK, 'AL32UTF8'))) || '?=');
		nSUBJECT_OFFSET := nSUBJECT_OFFSET + 9;
	END LOOP;
	UTL_SMTP.write_data(rMAIL_CONN, UTL_TCP.crlf);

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
				utl_smtp.write_raw_data(rMAIL_CONN, utl_encode.quoted_printable_encode(UTL_I18N.string_to_raw(vBUFFER, vORACLE_CHARSET)));
			EXCEPTION WHEN no_data_found THEN
				EXIT;
			END;
		END LOOP;
		UTL_SMTP.write_data(rMAIL_CONN, UTL_TCP.crlf || UTL_TCP.crlf);
	END IF;

	IF tATTACH IS NOT NULL THEN
		nATTACH_INDEX := tATTACH.FIRST;
		WHILE nATTACH_INDEX IS NOT NULL LOOP

			UTL_SMTP.write_data(rMAIL_CONN, '--' || vBOUNDARY || UTL_TCP.crlf);
			UTL_SMTP.write_data(rMAIL_CONN, 'Content-Type: ' || tATTACH(nATTACH_INDEX).vDATA_TYPE || '; name="' || tATTACH(nATTACH_INDEX).vATTACH_NAME || '"' || UTL_TCP.crlf);
			UTL_SMTP.write_data(rMAIL_CONN, 'Content-Transfer-Encoding: base64' || UTL_TCP.crlf);
			UTL_SMTP.write_data(rMAIL_CONN, 'Content-Disposition: attachment; filename="' || tATTACH(nATTACH_INDEX).vATTACH_NAME || '"' || UTL_TCP.crlf || UTL_TCP.crlf);

			FOR nCHUNK_INDEX IN 0 .. TRUNC((DBMS_LOB.getlength(tATTACH(nATTACH_INDEX).bATTACH_CONTENT) - 1 )/nSTEP) LOOP
				UTL_SMTP.write_data(rMAIL_CONN, UTL_RAW.cast_to_varchar2(UTL_ENCODE.base64_encode(DBMS_LOB.substr(tATTACH(nATTACH_INDEX).bATTACH_CONTENT, nSTEP, nCHUNK_INDEX * nSTEP + 1))) || UTL_TCP.crlf);
			END LOOP;

			nATTACH_INDEX := tATTACH.NEXT(nATTACH_INDEX);
		END LOOP;
	END IF;

	UTL_SMTP.write_data(rMAIL_CONN, '--' || vBOUNDARY || '--' || UTL_TCP.crlf);
	UTL_SMTP.close_data(rMAIL_CONN);
	nDATA_OPEN := 0;
	UTL_SMTP.quit(rMAIL_CONN);
EXCEPTION
	WHEN OTHERS THEN
		IF nCONNECTION_OPEN = 1 THEN
			BEGIN
				IF nDATA_OPEN = 1 THEN
					UTL_SMTP.close_connection(rMAIL_CONN);
				ELSE
					UTL_SMTP.quit(rMAIL_CONN);
				END IF;
			EXCEPTION
				WHEN OTHERS THEN
					-- Preserve the original error if SMTP cleanup also fails.
					NULL;
			END;
		END IF;
		RAISE;
END SEND_MAIL;

END PKG_EMAIL;
/
