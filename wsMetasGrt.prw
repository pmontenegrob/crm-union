#INCLUDE "TOTVS.CH"
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TBICONN.CH"
#INCLUDE "aarray.CH"
#Include "json.ch"
#INCLUDE "RESTFUL.CH"

WSRESTFUL crmmetas DESCRIPTION "Total Ventas"

	WSDATA limit      AS INTEGER
	WSDATA offset     AS INTEGER
	WSDATA code  AS STRING
	WSMETHOD GET DESCRIPTION "Ventas Vend" WSSYNTAX "/crmmetas"

END WSRESTFUL

WSMETHOD GET WSRECEIVE limit, offset, code WSSERVICE crmmetas
	LOCAL aClientes := {}
	local objClientes


	::SetContentType("application/json;charset=utf-8")

	OrdenConsul	:= GetNextAlias()

	cTipoCli :=	"%%" // filtro por ti|po de producto
	cCliCode :="%%" // codigo de producto


	//if !empty(::code)
	//	cCliCode := "% and (SA1.A1_COD+ SA1.A1_LOJA )= '"+ ::code +"' %"

	//endif



	BeginSql Alias OrdenConsul
		SELECT
			SUM(
				ROUND(
					CASE
						WHEN F.F2_MOEDA = 1
							THEN D.D2_TOTAL /(
							CASE
								WHEN ISNULL(SM2.M2_MOEDA2, 0) = 0
									THEN 6.96
								ELSE SM2.M2_MOEDA2
							END
						)
						ELSE D.D2_TOTAL
					END,
					2
				)
			) VNT_DOLAR,
			A3.A3_COD VEND_CART
		FROM
			SF2010 F 
		JOIN (
				SELECT
					D2_FILIAL,
					D2_DOC,
					D2_SERIE,
					D2_CLIENTE,
					D2_LOJA,
					D2_LOCAL,
					D2_COD,
					D2_QUANT,
					D2_PRUNIT,
					CASE
						WHEN D2_TES = '550'
							THEN D2_TOTAL
						ELSE D2_DESCON
					END D2_DESCON,
					
					CASE
						WHEN D2_TES = '550'
							THEN 0
						ELSE D2_TOTAL
					END D2_TOTAL,
				
					D2_PEDIDO,
					D2_BASIMP1,
					D2_CUSTO2,
					D2_CUSTO1,
					D2_PROMO,
					D2_TES,
					D2_CCUSTO,
					D2_UTPLIQ,
					D2_PRCVEN,
					
					D2_EMISSAO,
					D_E_L_E_T_,
					D2_DESC,
					D2_LOTECTL,
					D2_DTVALID
				FROM
					SD2010 
				WHERE D2_TES!='530' 
        		AND D2_ESPECIE='NF'
        	UNION ALL         
				SELECT
					D2_FILIAL,
					D2_DOC,
					D2_SERIE,
					D2_CLIENTE,
					D2_LOJA,
					D2_LOCAL,
					D2_COD,
					D2_QUANT,
					D2_PRUNIT,
					CASE
						WHEN D2_TES = '550'
							THEN D2_TOTAL
						ELSE D2_DESCON
					END D2_DESCON,
					
					CASE
						WHEN D2_TES = '550'
							THEN 0
						ELSE D2_TOTAL
					END D2_TOTAL,
					D2_PEDIDO,
					D2_BASIMP1,
					D2_CUSTO2,
					D2_CUSTO1,
					D2_PROMO,
					D2_TES,
					D2_CCUSTO,
					D2_UTPLIQ,
					D2_PRCVEN,
					
					D2_EMISSAO,
					D_E_L_E_T_,
					D2_DESC,
					D2_LOTECTL,
					D2_DTVALID
				FROM
					SD2010 
				WHERE D2_TES='531'
    			AND D2_ESPECIE='RFN'              
				) D
			ON F.D_E_L_E_T_ != '*'
			AND D.D_E_L_E_T_ != '*' 
			AND F.F2_FILIAL = D.D2_FILIAL
			AND F.F2_DOC = D.D2_DOC
			AND F.F2_SERIE = D.D2_SERIE
			AND F.F2_CLIENTE = D.D2_CLIENTE
			AND F.F2_LOJA = D.D2_LOJA
		JOIN SA1010 A  
		ON A.D_E_L_E_T_ != '*' 
			
			AND F.F2_CLIENTE = A.A1_COD
			AND F.F2_LOJA = A.A1_LOJA
		LEFT JOIN SA3010 VEND  
		ON VEND.D_E_L_E_T_ != '*'
			AND F.F2_VEND1 = VEND.A3_COD
		JOIN SB1010 PRD  
		ON PRD.D_E_L_E_T_ != '*' 
			AND D.D2_COD = PRD.B1_COD
		JOIN CTT010 CC  
		ON CC.D_E_L_E_T_ != '*' 
			AND D.D2_CCUSTO = CTT_CUSTO
		JOIN SA3010 A3  
			ON A3.D_E_L_E_T_ != '*' 
			AND A.A1_VEND = A3.A3_COD
		LEFT JOIN SC5010 C5  
			ON C5.D_E_L_E_T_ != '*' 
			AND D.D2_FILIAL = C5.C5_FILIAL
			AND D.D2_PEDIDO = C5.C5_NUM
		LEFT JOIN Z17010 SUBCATEG  
			ON PRD.B1_USUBCAT = SUBCATEG.Z17_COD 
			AND SUBCATEG.D_E_L_E_T_ != '*'
		LEFT JOIN SX5010 GRPNEG  
			ON GRPNEG.D_E_L_E_T_ != '*'
			AND GRPNEG.X5_TABELA = 'ZX'
			AND GRPNEG.X5_CHAVE = PRD.B1_UGRPNEG
		LEFT JOIN SX5010 GRPPL  
			ON GRPPL.D_E_L_E_T_ != '*'
			AND GRPPL.X5_TABELA = 'ZY'
			AND GRPPL.X5_CHAVE = PRD.B1_UGRPPL
		LEFT JOIN SX5010 CATPL  
			ON CATPL.D_E_L_E_T_ != '*'
			AND CATPL.X5_TABELA = 'ZZ'
			AND CATPL.X5_CHAVE = PRD.B1_UCATPL
		LEFT JOIN Z25010 Z25  
			ON D.D2_UTPLIQ = Z25_CODIGO 
		LEFT JOIN SF4010 F4  
			ON F4.D_E_L_E_T_ != '*'
			AND D.D2_TES = F4.F4_CODIGO
		LEFT JOIN SM2010 SM2  
			ON SM2.D_E_L_E_T_ != '*'
			AND F.F2_EMISSAO = SM2.M2_DATA
		WHERE
			F.F2_EMISSAO BETWEEN FORMAT(DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0), 'yyyyMMdd') AND FORMAT(EOMONTH(GETDATE()), 'yyyyMMdd')
		GROUP BY A3.A3_COD
	EndSql

	DbSelectArea(OrdenConsul) // seleccionar area Area

	While !(OrdenConsul)->(Eof())

		objClientes := JsonObject():new()
		objClientes['VNT_DOLAR']	:= (OrdenConsul)->VNT_DOLAR
		objClientes['VEND_CART']	:= ALLTRIM((OrdenConsul)->VEND_CART)

		aadd(aClientes,objClientes)
		(OrdenConsul)->(dbSkip())
	END

	cJson := FWJsonSerialize(aClientes,.T.,.T.)

	cJson := EncodeUtf8(cJson)
	cJson := DecodeUTF8(cJson)

	::SetResponse(cJson)

Return .T.
