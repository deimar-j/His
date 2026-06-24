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
            cur.execute("""
                SELECT COALESCE(MAX(CLI_COD), 0) + 1
                FROM CLIENTE
                """)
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
            # =========================
            # CLIENTE
            # =========================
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

            # =========================
            # CLIENTEPAIS
            # Operação              = CLI_TIPDOC
            # Cidade SIFEN          = CLI_CIDADE_PAIS
            # Dpto SIFEN            = CLI_DEPAR_PAIS
            # Distrito SIFEN        = CLI_DIST_PAIS
            # Fornecedor da dívida  = CLI_FORDIV
            # =========================
            cur.execute(
                """
                UPDATE OR INSERT INTO CLIENTEPAIS (
                    CLI_COD,
                    CLI_CIDADE_PAIS,
                    CLI_DEPAR_PAIS,
                    CLI_DIST_PAIS,
                    CLI_TIPDOC,
                    CLI_FORDIV
                )
                VALUES (?, ?, ?, ?, ?, ?)
                MATCHING (CLI_COD)
                """,
                (
                    codigo,
                    cidade_sifen,
                    dpto_sifen,
                    distrito_sifen,
                    operacao,
                    fornecedor_divida,
                ),
            )

            # =========================
            # CLIENTEINFORMA
            # Desconto máximo   = CLI_DESMAX
            # Limite de crédito = CLI_LIMCRE
            # =========================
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
            return True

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
