from flask import Flask, Response
import mysql.connector as mysql
import json
import os

servico = Flask("dicas")

DESCRICAO = "serviço de listagem das dicas de inglês, com paginação (lazy-loading)"
VERSAO = "1.0"

SERVIDOR_BANCO = os.environ["BANCO_SERVIDOR"]
USUARIO_BANCO = os.environ["BANCO_USUARIO"]
SENHA_BANCO = os.environ["BANCO_SENHA"]
NOME_BANCO = os.environ["BANCO_NOME"]

TAMANHO_MAXIMO_PAGINA = 50

def get_conexao_bd():
    return mysql.connect(host=SERVIDOR_BANCO, user=USUARIO_BANCO, password=SENHA_BANCO,
                         database=NOME_BANCO, charset="utf8mb4")

def responder(dados, status=200):
    return Response(json.dumps(dados), status=status, mimetype="application/json")

@servico.get("/info")
def get_info():
    return responder({"descricao": DESCRICAO, "versao": VERSAO})

@servico.get("/<int:ultima_dica>/<int:tamanho_pagina>")
def get_dicas(ultima_dica, tamanho_pagina):
    tamanho_pagina = min(tamanho_pagina, TAMANHO_MAXIMO_PAGINA)

    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        "SELECT id, titulo, conteudo FROM dicas WHERE id > %s ORDER BY id LIMIT %s",
        (ultima_dica, tamanho_pagina),
    )
    dicas = cursor.fetchall()

    cursor.close()
    conexao.close()

    return responder(dicas)

if __name__ == "__main__":
    servico.run(host="0.0.0.0")
