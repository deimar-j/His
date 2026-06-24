class ClienteRepository:
    def __init__(self, con):
        self.con = con

    # =========================
    # UTILITÁRIOS
    # =========================
    @staticmethod
    def _blob_to_text(valor):
        if valor is None:
            return None

        if isinstance(valor, bytes):
            return valor.decode("utf-8", errors="ignore")

        try:
            return valor.read().decode("utf-8", errors="ignore")
        except Exception:
            return valor

    @staticmethod
    def _somente_numeros(valor: str, tamanho: int | None = None):
        texto = "".join(filter(str.isdigit, valor or ""))

        if tamanho:
            return texto[:tamanho]

        return texto

    # =========================
    # LISTAR CLIENTES
    # =========================
    def listar_clientes(self, codigo: str = "", nome: str = ""):
        cur = self.con.cursor()

        try:
            codigo = codigo.strip()
            nome = nome.strip()

            sql = """
                SELECT FIRST 50
                    CLI_COD,
                    CLI_NOM,
                    CLI_TEL,
                    CLI_CEL,
                    CLI_EMA
                FROM CLIENTE
                WHERE 1 = 1
            """

            params = []

            if codigo:
                sql += " AND CAST(CLI_COD AS VARCHAR(20)) = ? "
                params.append(codigo)

            if nome:
                sql += " AND UPPER(CLI_NOM) LIKE UPPER(?) "
                params.append(f"%{nome}%")

            sql += " ORDER BY CLI_NOM "

            cur.execute(sql, tuple(params))
            rows = cur.fetchall()

            return [
                {
                    "codigo": str(row[0]),
                    "nome": row[1],
                    "telefone": row[2],
                    "celular": row[3],
                    "email": row[4],
                }
                for row in rows
            ]

        finally:
            cur.close()

    # =========================
    # BUSCAR CLIENTE
    # =========================
    def buscar_cliente(self, codigo: str):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                SELECT
                    C.CLI_COD,
                    C.CLI_NOM,
                    C.CLI_FAN,
                    C.CLI_END,
                    C.CLI_TEL,
                    C.CLI_CEL,
                    C.CLI_EMA,
                    C.CLI_CID,
                    C.CLI_EST,

                    C.CLI_CINROVEN,
                    CP.CLI_CINRO,
                    C.CLI_TIP,
                    C.CLI_ATI,
                    CP.CLI_NAC,

                    C.CLI_FOR,
                    CASE C.CLI_FOR
                        WHEN 0 THEN 'Cliente'
                        WHEN 1 THEN 'Fornecedor'
                        WHEN 2 THEN 'Ambos'
                        WHEN 3 THEN 'Outros'
                        WHEN 4 THEN 'Transportador'
                        WHEN 5 THEN 'Funcionario'
                        ELSE ''
                    END AS TIPO_CLIENTE_DESC,

                    CP.CLI_CATFIS,
                    CASE CP.CLI_CATFIS
                        WHEN 0 THEN 'Isento'
                        WHEN 1 THEN 'Tributado'
                        ELSE ''
                    END AS CATEGORIA_FISCAL_DESC,

                    CP.CLI_PAIS,
                    CP.CLI_TIMB,
                    CP.CLI_VCTOTIMB,

                    CP.CLI_REGIMP,
                    CP.CLI_REGDIS,
                    CP.CLI_AUTCOM,
                    CP.CLI_NOMPRO,
                    CP.CLI_LOCTRA,
                    CP.CLI_AUTRET,
                    C.CLI_DTA,
                    C.CLI_DTAATU,

                    C.CLI_CHK,
                    CASE C.CLI_CHK
                        WHEN 1 THEN 'Ativo'
                        WHEN 0 THEN 'Inativo'
                        ELSE ''
                    END AS CLIENTE_STATUS_DESC,

                    CP.CLI_DIPLOM,
                    CASE CP.CLI_DIPLOM
                        WHEN '1' THEN 'Sim'
                        ELSE 'Não'
                    END AS DIPLOMATICO_DESC,

                    CP.CLI_EXPOR,
                    CASE CP.CLI_EXPOR
                        WHEN '1' THEN 'Sim'
                        ELSE 'Não'
                    END AS EXPORTACAO_DESC,

                    CP.CLI_REG,
                    CASE CP.CLI_REG
                        WHEN 'S' THEN 'Sim'
                        WHEN 'N' THEN 'Não'
                        ELSE CP.CLI_REG
                    END AS REGISTRO_DESC,

                    CP.CLI_DTAVIS,
                    CP.CLI_DTAPAG,

                    C.CLI_TABPRE,
                    TP.TAB_DES,

                    CI.CLI_DESMAX,
                    CI.CLI_LIMCRE,

                    CP.CLI_CIDADE_PAIS,
                    CID.CID_NOM,

                    CP.CLI_DEPAR_PAIS,
                    (
                        SELECT FIRST 1 D.DEP_DES
                        FROM DEPARTAMENTO_PAIS D
                        WHERE D.DEP_COD = CP.CLI_DEPAR_PAIS
                    ) AS DEP_DES,

                    CP.CLI_DIST_PAIS,
                    (
                        SELECT FIRST 1 DI.DIS_DES
                        FROM DISTRITO_PAIS DI
                        WHERE DI.DIS_COD = CP.CLI_DIST_PAIS
                    ) AS DIS_DES,

                    CP.CLI_TIPDOC,
                    TD.DOC_DES,

                    C.CLI_FORPAG,
                    PG.PAG_DES,

                    C.CLI_TABPAG,
                    TPG.TIP_DES,

                    CP.CLI_FORDIV,
                    FD.CLI_NOM
                FROM CLIENTE C
                LEFT JOIN CLIENTEPAIS CP
                    ON CP.CLI_COD = C.CLI_COD
                LEFT JOIN TABPRECOS TP
                    ON TP.TAB_COD = C.CLI_TABPRE
                LEFT JOIN CLIENTEINFORMA CI
                    ON CI.CLI_COD = C.CLI_COD
                LEFT JOIN CIDADE CID
                    ON CID.CID_COD = CP.CLI_CIDADE_PAIS
                LEFT JOIN TIPODOCUMENTO TD
                    ON TD.DOC_COD = CP.CLI_TIPDOC
                LEFT JOIN CONDICAOPAGAMENTO PG
                    ON PG.PAG_COD = C.CLI_FORPAG
                LEFT JOIN TIPOPGTO TPG
                    ON TPG.TIP_COD = C.CLI_TABPAG
                LEFT JOIN CLIENTE FD
                    ON FD.CLI_COD = CP.CLI_FORDIV
                WHERE C.CLI_COD = ?
                """,
                (codigo,),
            )

            row = cur.fetchone()

            if not row:
                return None

            return {
                "codigo": str(row[0]),
                "nome": row[1],
                "fantasia": row[2],
                "endereco": row[3],
                "telefone": row[4],
                "celular": row[5],
                "email": row[6],
                "cidade": row[7],
                "estado": row[8],
                "vencimento_registro": str(row[9]) if row[9] else None,
                "numero_registro": row[10],
                "cliente_tipo": row[11],
                "atividade": row[12],
                "nacionalidade": row[13],
                "tipo_cliente": row[14],
                "tipo_cliente_desc": row[15],
                "categoria_fiscal": row[16],
                "categoria_fiscal_desc": row[17],
                "pais": row[18],
                "timbrado": row[19],
                "vencimento_timbrado": str(row[20]) if row[20] else None,
                "registro_importador": row[21],
                "registro_distribuidor": row[22],
                "autorizado_compra": row[23],
                "nome_proprietario": row[24],
                "local_trabalho": row[25],
                "autorizado_retirada": row[26],
                "data_admissao": str(row[27]) if row[27] else None,
                "data_modificacao": str(row[28]) if row[28] else None,
                "cliente_status": row[29],
                "cliente_status_desc": row[30],
                "diplomatico": row[31],
                "diplomatico_desc": row[32],
                "exportacao": row[33],
                "exportacao_desc": row[34],
                "registro": row[35],
                "registro_desc": row[36],
                "dia_visita": row[37],
                "dia_pagamento": row[38],
                "tabela_preco": row[39],
                "tabela_preco_desc": row[40],
                "desconto_maximo": row[41],
                "limite_credito": row[42],
                "cidade_sifen": row[43],
                "cidade_sifen_desc": row[44],
                "dpto_sifen": row[45],
                "dpto_sifen_desc": row[46],
                "distrito_sifen": row[47],
                "distrito_sifen_desc": row[48],
                "operacao": row[49],
                "operacao_desc": row[50],
                "condicao_pagamento": row[51],
                "condicao_pagamento_desc": row[52],
                "prazo_pagamento": row[53],
                "prazo_pagamento_desc": row[54],
                "fornecedor_divida": row[55],
                "fornecedor_divida_desc": row[56],
            }

        finally:
            cur.close()

    # =========================
    # CRIAR CLIENTE
    # =========================
    def criar_cliente(
        self,
        nome: str,
        fantasia: str = None,
        endereco: str = None,
        telefone: str = None,
        celular: str = None,
        email: str = None,
        cidade: int = None,
        estado: str = None,
        vencimento_registro: str = None,
        numero_registro: str = None,
        cliente_tipo: str = None,
        atividade: int = None,
        nacionalidade: str = None,
        tipo_cliente: int = 0,
        categoria_fiscal: int = None,
        pais: int = 8508,
        timbrado: str = None,
        vencimento_timbrado: str = None,
        registro_importador: str = None,
        registro_distribuidor: str = None,
        autorizado_compra: str = None,
        nome_proprietario: str = None,
        local_trabalho: str = None,
        autorizado_retirada: str = None,
        data_admissao: str = None,
        data_modificacao: str = None,
        cliente_status: int = 1,
        diplomatico: str = None,
        exportacao: str = None,
        registro: str = None,
        dia_visita: str = None,
        dia_pagamento: str = None,
        tabela_preco: int = None,
        desconto_maximo: float = None,
        limite_credito: float = None,
        cidade_sifen: int = None,
        dpto_sifen: int = None,
        distrito_sifen: int = None,
        operacao: int = None,
        condicao_pagamento: int = None,
        prazo_pagamento: int = None,
        fornecedor_divida: int = None,
    ):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                SELECT COALESCE(MAX(CLI_COD), 0) + 1
                FROM CLIENTE
                """
            )
            novo_codigo = cur.fetchone()[0]

            cur.execute(
                """
                INSERT INTO CLIENTE (
                    CLI_COD,
                    CLI_NOM,
                    CLI_FAN,
                    CLI_END,
                    CLI_TEL,
                    CLI_CEL,
                    CLI_EMA,
                    CLI_CID,
                    CLI_EST,
                    CLI_CINROVEN,
                    CLI_TIP,
                    CLI_ATI,
                    CLI_FOR,
                    CLI_DTA,
                    CLI_DTAATU,
                    CLI_CHK,
                    CLI_TABPRE,
                    CLI_FORPAG,
                    CLI_TABPAG
                )
                VALUES (
                    ?, ?, ?, ?, ?, ?, ?, ?, ?,
                    ?, ?, ?, ?,
                    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP,
                    ?, ?, ?, ?
                )
                """,
                (
                    novo_codigo,
                    nome,
                    fantasia,
                    endereco,
                    telefone,
                    celular,
                    email,
                    cidade,
                    estado,
                    vencimento_registro,
                    cliente_tipo,
                    atividade,
                    tipo_cliente,
                    cliente_status,
                    tabela_preco,
                    condicao_pagamento,
                    prazo_pagamento,
                ),
            )

            cur.execute(
                """
                INSERT INTO CLIENTEPAIS (
                    CLI_COD,
                    CLI_CINRO,
                    CLI_NAC,
                    CLI_CATFIS,
                    CLI_PAIS,
                    CLI_ZONA,
                    CLI_TIMB,
                    CLI_VCTOTIMB,
                    CLI_REGIMP,
                    CLI_REGDIS,
                    CLI_AUTCOM,
                    CLI_NOMPRO,
                    CLI_LOCTRA,
                    CLI_AUTRET,
                    CLI_DIPLOM,
                    CLI_EXPOR,
                    CLI_REG,
                    CLI_DTAVIS,
                    CLI_DTAPAG,
                    CLI_CIDADE_PAIS,
                    CLI_DEPAR_PAIS,
                    CLI_DIST_PAIS,
                    CLI_TIPDOC,
                    CLI_FORDIV
                )
                VALUES (
                    ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,
                    ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
                )
                """,
                (
                    novo_codigo,
                    numero_registro,
                    nacionalidade,
                    categoria_fiscal,
                    pais or 8508,
                    0,
                    timbrado,
                    vencimento_timbrado,
                    registro_importador,
                    registro_distribuidor,
                    autorizado_compra,
                    nome_proprietario,
                    local_trabalho,
                    autorizado_retirada,
                    diplomatico,
                    exportacao,
                    registro,
                    dia_visita,
                    dia_pagamento,
                    cidade_sifen,
                    dpto_sifen,
                    distrito_sifen,
                    operacao,
                    fornecedor_divida,
                ),
            )

            cur.execute(
                """
                INSERT INTO CLIENTEINFORMA (
                    CLI_COD,
                    CLI_DESMAX,
                    CLI_LIMCRE
                )
                VALUES (?, ?, ?)
                """,
                (
                    novo_codigo,
                    desconto_maximo,
                    limite_credito,
                ),
            )

            self.con.commit()
            return novo_codigo

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # ATUALIZAR CLIENTE
    # =========================
    def atualizar_cliente(
        self,
        codigo: int,
        nome: str,
        fantasia: str = None,
        endereco: str = None,
        telefone: str = None,
        celular: str = None,
        email: str = None,
        tabela_preco: int = None,
        condicao_pagamento: int = None,
        prazo_pagamento: int = None,
        fornecedor_divida: int = None,
        cidade_sifen: int = None,
        dpto_sifen: int = None,
        distrito_sifen: int = None,
        operacao: int = None,
        desconto_maximo: float = None,
        limite_credito: float = None,
    ):
        cur = self.con.cursor()

        try:
            # CLIENTE:
            # - Tabela de preços      = CLI_TABPRE
            # - Condição pagamento    = CLI_FORPAG
            # - Prazo de pagamento    = CLI_TABPAG
            cur.execute(
                """
                UPDATE CLIENTE
                   SET CLI_NOM = ?,
                       CLI_FAN = ?,
                       CLI_END = ?,
                       CLI_TEL = ?,
                       CLI_CEL = ?,
                       CLI_EMA = ?,
                       CLI_TABPRE = ?,
                       CLI_FORPAG = ?,
                       CLI_TABPAG = ?,
                       CLI_DTAATU = CURRENT_TIMESTAMP
                 WHERE CLI_COD = ?
                """,
                (
                    nome,
                    fantasia,
                    endereco,
                    telefone,
                    celular,
                    email,
                    tabela_preco,
                    condicao_pagamento,
                    prazo_pagamento,
                    codigo,
                ),
            )

            if cur.rowcount == 0:
                self.con.rollback()
                raise Exception("Cliente não encontrado para atualizar")

            # CLIENTEPAIS:
            # - Operação              = CLI_TIPDOC
            # - Cidade SIFEN          = CLI_CIDADE_PAIS
            # - Dpto SIFEN            = CLI_DEPAR_PAIS
            # - Distrito SIFEN        = CLI_DIST_PAIS
            # - Fornecedor da dívida  = CLI_FORDIV
            cur.execute(
                """
                UPDATE OR INSERT INTO CLIENTEPAIS (
                    CLI_COD,
                    CLI_FORDIV,
                    CLI_CIDADE_PAIS,
                    CLI_DEPAR_PAIS,
                    CLI_DIST_PAIS,
                    CLI_TIPDOC
                )
                VALUES (?, ?, ?, ?, ?, ?)
                MATCHING (CLI_COD)
                """,
                (
                    codigo,
                    fornecedor_divida,
                    cidade_sifen,
                    dpto_sifen,
                    distrito_sifen,
                    operacao,
                ),
            )

            # CLIENTEINFORMA:
            # - Desconto máximo       = CLI_DESMAX
            # - Limite de crédito     = CLI_LIMCRE
            cur.execute(
                """
                UPDATE OR INSERT INTO CLIENTEINFORMA (
                    CLI_COD,
                    CLI_DESMAX,
                    CLI_LIMCRE
                )
                VALUES (?, ?, ?)
                MATCHING (CLI_COD)
                """,
                (
                    codigo,
                    desconto_maximo,
                    limite_credito,
                ),
            )

            self.con.commit()

            return {
                "mensagem": "Cliente atualizado com sucesso",
                "codigo": codigo,
            }

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # EXCLUIR CLIENTE DEFINITIVO
    # =========================
    def excluir_cliente(self, codigo: int):
        cur = self.con.cursor()

        try:
            cur.execute("DELETE FROM CLIFORSOCIOS WHERE SOC_CLI = ?", (codigo,))
            cur.execute("DELETE FROM CLIENTEINFORMA WHERE CLI_COD = ?", (codigo,))
            cur.execute("DELETE FROM CLIENTEPAIS WHERE CLI_COD = ?", (codigo,))
            cur.execute("DELETE FROM CLIENTEFOTO WHERE CLI_COD = ?", (codigo,))
            cur.execute("DELETE FROM CLIENTE WHERE CLI_COD = ?", (codigo,))
            self.con.commit()

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # INATIVAR CLIENTE
    # =========================
    def inativar_cliente(self, codigo: int):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                UPDATE CLIENTE
                   SET CLI_CHK = 0
                 WHERE CLI_COD = ?
                """,
                (codigo,),
            )
            self.con.commit()

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # ATIVAR CLIENTE
    # =========================
    def ativar_cliente(self, codigo: int):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                UPDATE CLIENTE
                   SET CLI_CHK = 1
                 WHERE CLI_COD = ?
                """,
                (codigo,),
            )
            self.con.commit()

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # LISTAR SÓCIOS
    # =========================
    def listar_socios(self, codigo: str):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                SELECT
                    SOC_CLI,
                    SOC_COD,
                    SOC_NOM,
                    SOC_CPF,
                    SOC_CAP,
                    SOC_TEL,
                    SOC_CEL,
                    SOC_END,
                    SOC_NUM,
                    CLI_EMA,
                    SOC_MMO,
                    CASE
                        WHEN SOC_CHK = 0 THEN 'Ina'
                        ELSE 'Ati'
                    END AS STATUS
                FROM CLIFORSOCIOS
                WHERE SOC_CLI = ?
                ORDER BY SOC_COD
                """,
                (codigo,),
            )

            rows = cur.fetchall()
            lista = []

            for row in rows:
                observacao = self._blob_to_text(row[10])

                lista.append(
                    {
                        "cliente": row[0],
                        "codigo": row[1],
                        "nome": row[2],
                        "cpf": row[3],
                        "cargo": row[4],
                        "telefone": row[5],
                        "celular": row[6],
                        "endereco": row[7],
                        "numero": row[8],
                        "email": row[9],
                        "observacao": observacao,
                        "status": row[11],
                    }
                )

            return lista

        finally:
            cur.close()

    # =========================
    # CRIAR SÓCIO
    # =========================
    def criar_socio(self, cliente_codigo: int, dados):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                SELECT COALESCE(MAX(SOC_COD), 0) + 1
                FROM CLIFORSOCIOS
                """
            )
            socio_codigo = cur.fetchone()[0]

            cpf = self._somente_numeros(dados.cpf, 11)
            cargo = int(dados.cargo) if str(dados.cargo or "").isdigit() else None
            observacao = dados.observacao.encode("utf-8") if dados.observacao else None
            status = 1 if dados.status == "Ati" else 0

            cur.execute(
                """
                INSERT INTO CLIFORSOCIOS (
                    SOC_COD,
                    SOC_CLI,
                    SOC_NOM,
                    SOC_CPF,
                    SOC_CAP,
                    SOC_TEL,
                    SOC_CEL,
                    SOC_END,
                    SOC_NUM,
                    CLI_EMA,
                    SOC_MMO,
                    SOC_CHK
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    socio_codigo,
                    cliente_codigo,
                    dados.nome,
                    cpf,
                    cargo,
                    dados.telefone,
                    dados.celular,
                    dados.endereco,
                    dados.numero,
                    dados.email,
                    observacao,
                    status,
                ),
            )

            self.con.commit()
            return socio_codigo

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # ATUALIZAR SÓCIO
    # =========================
    def atualizar_socio(self, cliente_codigo: int, socio_codigo: int, dados):
        cur = self.con.cursor()

        try:
            cpf = self._somente_numeros(dados.cpf, 11)
            observacao = dados.observacao.encode("utf-8") if dados.observacao else None
            status = 1 if dados.status == "Ati" else 0

            cur.execute(
                """
                UPDATE CLIFORSOCIOS
                   SET SOC_NOM = ?,
                       SOC_CPF = ?,
                       SOC_CAP = ?,
                       SOC_TEL = ?,
                       SOC_CEL = ?,
                       SOC_END = ?,
                       SOC_NUM = ?,
                       CLI_EMA = ?,
                       SOC_MMO = ?,
                       SOC_CHK = ?
                 WHERE SOC_COD = ?
                   AND SOC_CLI = ?
                """,
                (
                    dados.nome,
                    cpf,
                    dados.cargo,
                    dados.telefone,
                    dados.celular,
                    dados.endereco,
                    dados.numero,
                    dados.email,
                    observacao,
                    status,
                    socio_codigo,
                    cliente_codigo,
                ),
            )

            self.con.commit()

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()

    # =========================
    # EXCLUIR SÓCIO
    # =========================
    def excluir_socio(self, cliente_codigo: int, socio_codigo: int):
        cur = self.con.cursor()

        try:
            cur.execute(
                """
                DELETE FROM CLIFORSOCIOS
                 WHERE SOC_COD = ?
                   AND SOC_CLI = ?
                """,
                (
                    socio_codigo,
                    cliente_codigo,
                ),
            )

            self.con.commit()

        except Exception as e:
            self.con.rollback()
            raise e

        finally:
            cur.close()
