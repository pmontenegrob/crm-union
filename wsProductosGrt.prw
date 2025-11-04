#INCLUDE "TOTVS.CH"
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TBICONN.CH"
#INCLUDE "aarray.CH"
#Include "json.ch"
#INCLUDE "RESTFUL.CH"

WSRESTFUL crmproducts DESCRIPTION "Productos CRM"

	WSDATA limit      AS INTEGER
	WSDATA offset     AS INTEGER
	WSDATA code  AS STRING
	WSMETHOD GET DESCRIPTION "Productos CRM" WSSYNTAX "/crmproducts"

END WSRESTFUL

WSMETHOD GET WSRECEIVE limit, offset, code WSSERVICE crmproducts
	LOCAL aProds := {}
	local objProducto
	

	::SetContentType("application/json;charset=utf-8")

	OrdenConsul	:= GetNextAlias()
	
	cTipoProd :=	"%%" // filtro por tipo de producto
	cProdCode :="%%" // codigo de producto
	

	if !empty(::code)
		cProdCode := "% AND B1_COD = '"+ ::code +"' %"
	endif



	BeginSql Alias OrdenConsul
		select B1_COD as SKU, B1_DESC AS DESCRIPCION, Z16.Z16_DESCRI AS FABRICANTE ,  Z22.Z22_DESCRI AS DES, Z24.Z24_DESCRI AS SUBDES,
		ISNULL(PVP.DA1_PRCVEN, 0) Precio_PVP, 
		ISNULL(PVI.DA1_PRCVEN,0) Precio_PVI
		from SB1010 SB1
		left join Z16010 Z16 on SB1.B1_UFABRIC = Z16.Z16_COD
		left join Z22010 Z22 on SB1.B1_UDIVISI = Z22.Z22_COD
		left join Z24010 Z24 on SB1.B1_USUBDES = Z24.Z24_COD
		left join DA1010 PVP ON PVP.D_E_L_E_T_ != '*'
		AND SB1.B1_COD = PVP.DA1_CODPRO 
		AND PVP.DA1_CODTAB = '005' AND PVP.DA1_FILIAL = '0105'
		left join DA1010 PVI ON PVI.D_E_L_E_T_ != '*'
		AND SB1.B1_COD = PVI.DA1_CODPRO 
		AND PVI.DA1_CODTAB = '004' AND  PVI.DA1_FILIAL = '0105'
		WHERE SB1.D_E_L_E_T_ =' ' 
		and B1_UESTPRO ='1' 
		AND SB1.B1_LOCPAD !='GG'
		AND SB1.B1_TIPO IN ('ME','SM','MP')
		%Exp:cProdCode%
	EndSql

	DbSelectArea(OrdenConsul) // seleccionar area Area

	While !(OrdenConsul)->(Eof())

		objProducto := JsonObject():new()
		objProducto['SKU']	:= (OrdenConsul)->SKU
		objProducto['DESCRIPCION']	:= ALLTRIM((OrdenConsul)->DESCRIPCION)
		objProducto['FABRICANTE']	:= ALLTRIM((OrdenConsul)->FABRICANTE)
		objProducto['DES']	:= ALLTRIM((OrdenConsul)->DES)
		objProducto['SUBDES']	:= ALLTRIM((OrdenConsul)->SUBDES)
		objProducto['Precio_PVP']	:= (OrdenConsul)->Precio_PVP
		objProducto['Precio_PVI']	:= (OrdenConsul)->Precio_PVI
		aadd(aProds,objProducto)
		(OrdenConsul)->(dbSkip())
	END

	cJson := FWJsonSerialize(aProds,.T.,.T.)

	cJson := EncodeUtf8(cJson)
	cJson := DecodeUTF8(cJson)

	::SetResponse(cJson)

Return .T.
