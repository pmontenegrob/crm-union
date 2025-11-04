#INCLUDE "TOTVS.CH"
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TBICONN.CH"
#INCLUDE "aarray.CH"
#Include "json.ch"
#INCLUDE "RESTFUL.CH"

WSRESTFUL crmclientes DESCRIPTION "Clientes CRM"

	WSDATA limit      AS INTEGER
	WSDATA offset     AS INTEGER
	WSDATA code  AS STRING
	WSMETHOD GET DESCRIPTION "Clientes CRM" WSSYNTAX "/crmclientes"

END WSRESTFUL

WSMETHOD GET WSRECEIVE limit, offset, code WSSERVICE crmclientes
	LOCAL aClientes := {}
	local objClientes
	

	::SetContentType("application/json;charset=utf-8")

	OrdenConsul	:= GetNextAlias()
	
	cTipoCli :=	"%%" // filtro por tipo de producto
	cCliCode :="%%" // codigo de producto
	

	if !empty(::code)
		cCliCode := "% and (SA1.A1_COD+ SA1.A1_LOJA )= '"+ ::code +"' %"

	endif



	BeginSql Alias OrdenConsul
		select (A1_COD+A1_LOJA) AS CODIGO_UNICO ,CASE 
		WHEN SA1.A1_MSBLQL ='1'  THEN 'Inactivo' 
		WHEN SA1.A1_MSBLQL ='2'  THEN 'Activo'  
		ELSE 'Sin asignar'END as ESTADO,A1_COD AS CLIENTE, 
		SA1.A1_LOJA AS TIENDA ,
		A1_NOME AS NOMBRE_CLIENTE, 
		A1_NREDUZ AS NOMBRE_FANTASIA ,
		A1_CGC AS CI, A1_ULUGEXP AS EXP_CI,
		A1_DTNASC AS F_NACIMIENTO,
		A1_UCNOMGR AS NOM_GRUPOCLI,
		A1_UNOMFAC AS RAZON_SOCIAL, 
		A1_UNITFAC AS NIT,A1_TEL AS TELEFONO, 
		SA1.A1_EMAIL AS EMAIL,
		A1_UCELULA AS CELULAR , A1_ENDENT AS DIRECCION ,
		SA1.A1_LC AS LIMITE_CREDITO, SA1.A1_COND AS COND_PAGO, SE4.E4_DESCRI ,A1_UCTIPE AS TIPO_CLIENTE,SX5.X5_DESCRI AS TIPO_CLIENTE1,A1_VEND AS VENDEDOR,
		A3_NOME AS NOMBRE_VENDEDOR, SA1.A1_UCCC AS CC, CTT.CTT_DESC01 AS NOMBRE_CC, SA1.A1_TABPADR AS LISTA_PRECIO, DA0.DA0_DESCRI AS DESC_LISTA_PRECIO,
		CASE 
		WHEN SA1.A1_UCTIPO ='1'  THEN 'DGAN' 
		WHEN SA1.A1_UCTIPO ='2'  THEN 'DIN' 
		WHEN SA1.A1_UCTIPO ='3'  THEN 'PETS'
		WHEN SA1.A1_UCTIPO ='4'  THEN 'DACER' 
		WHEN SA1.A1_UCTIPO ='5'  THEN 'ECOM' 
		ELSE 'Sin asignar'
		END AS BASE_CLIENTE,
		Z20_PROVIN AS PROVINCIA,
		Z20_MUNICI AS MUNICIPIO,
		Z20_DEPART AS DEPARTAMENTO
		from SA1010 SA1
		LEFT JOIN SA3010 A3 ON A3.D_E_L_E_T_ != '*' AND SA1.A1_VEND = A3.A3_COD
		LEFT JOIN CTT010 CTT ON CTT.D_E_L_E_T_ != '*' AND SA1.A1_UCCC = CTT.CTT_CUSTO
		LEFT JOIN SE4010 SE4 ON SE4.D_E_L_E_T_ != '*' AND SA1.A1_COND = SE4.E4_CODIGO
		LEFT JOIN DA0010 DA0 ON DA0.D_E_L_E_T_ != '*' AND SA1.A1_TABPADR = DA0.DA0_CODTAB AND DA0.DA0_FILIAL = '0105'
		LEFT JOIN Z20010 Z20 ON Z20.D_E_L_E_T_ != '*' AND SA1.A1_COD_MUN = Z20.Z20_COD
		LEFT JOIN SX5010 SX5 ON SX5.D_E_L_E_T_ != '*' AND SA1.A1_TIPO = SX5.X5_CHAVE AND SX5.X5_TABELA ='1T'
		where SA1.A1_LOJA <='58'
		and SA1.D_E_L_E_T_ =' '
		%Exp:cCliCode%
		
	EndSql

	DbSelectArea(OrdenConsul) // seleccionar area Area

	While !(OrdenConsul)->(Eof())

objClientes := JsonObject():new()
		objClientes['CODIGO_UNICO']	:= (OrdenConsul)->CODIGO_UNICO
		objClientes['CLIENTE']	:= ALLTRIM((OrdenConsul)->CLIENTE)
		objClientes['TIENDA']	:= ALLTRIM((OrdenConsul)->TIENDA)
		objClientes['NOMBRE_CLIENTE']	:= ALLTRIM((OrdenConsul)->NOMBRE_CLIENTE)
		objClientes['NOMBRE_FANTASIA']	:= ALLTRIM((OrdenConsul)->NOMBRE_FANTASIA)
		objClientes['CI']	:= ALLTRIM((OrdenConsul)->CI)
		objClientes['EXP_CI']	:= ALLTRIM((OrdenConsul)->EXP_CI)	
		objClientes['F_NACIMIENTO']	:= ALLTRIM((OrdenConsul)->F_NACIMIENTO)
		objClientes['RAZON_SOCIAL']	:= ALLTRIM((OrdenConsul)->RAZON_SOCIAL)
		objClientes['NIT']	:= ALLTRIM((OrdenConsul)->NIT)
		objClientes['TELEFONO']	:= ALLTRIM((OrdenConsul)->TELEFONO)
		objClientes['EMAIL']	:= ALLTRIM((OrdenConsul)->EMAIL)
		objClientes['CELULAR']	:= ALLTRIM((OrdenConsul)->CELULAR)
		objClientes['DIRECCION']	:= ALLTRIM((OrdenConsul)->DIRECCION)
		objClientes['LIMITE_CREDITO']	:= ALLTRIM((OrdenConsul)->LIMITE_CREDITO)
		objClientes['COND_PAGO']	:= ALLTRIM((OrdenConsul)->COND_PAGO)
		objClientes['E4_DESCRI']	:= ALLTRIM((OrdenConsul)->E4_DESCRI)
		objClientes['TIPO_CLIENTE']	:= ALLTRIM((OrdenConsul)->TIPO_CLIENTE)
		objClientes['TIPO_CLIENTE1']	:= ALLTRIM((OrdenConsul)->TIPO_CLIENTE1)
		objClientes['VENDEDOR']	:= ALLTRIM((OrdenConsul)->VENDEDOR)
		objClientes['NOMBRE_VENDEDOR']	:= ALLTRIM((OrdenConsul)->NOMBRE_VENDEDOR)
		objClientes['CC']	:= ALLTRIM((OrdenConsul)->CC)
		objClientes['NOMBRE_CC']	:= ALLTRIM((OrdenConsul)->NOMBRE_CC)
		objClientes['LISTA_PRECIO']	:= ALLTRIM((OrdenConsul)->LISTA_PRECIO)
		objClientes['DESC_LISTA_PRECIO']	:= ALLTRIM((OrdenConsul)->DESC_LISTA_PRECIO)
		objClientes['BASE_CLIENTE']	:= ALLTRIM((OrdenConsul)->BASE_CLIENTE)
		objClientes['ESTADO']	:= ALLTRIM((OrdenConsul)->ESTADO)
		objClientes['PROVINCIA']	:= ALLTRIM((OrdenConsul)->PROVINCIA)
		objClientes['MUNICIPIO']	:= ALLTRIM((OrdenConsul)->MUNICIPIO)
		objClientes['DEPARTAMENTO']	:= ALLTRIM((OrdenConsul)->DEPARTAMENTO)
		objClientes['NOM_GRUPOCLI']	:= ALLTRIM((OrdenConsul)->NOM_GRUPOCLI)
		aadd(aClientes,objClientes)
		(OrdenConsul)->(dbSkip())
	END

	cJson := FWJsonSerialize(aClientes,.T.,.T.)

	cJson := EncodeUtf8(cJson)
	cJson := DecodeUTF8(cJson)

	::SetResponse(cJson)

Return .T.
