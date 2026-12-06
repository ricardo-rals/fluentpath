from flask import Flask, Response, request
import mysql.connector as mysql
import json
import os

servico = Flask("contatos")

DESCRICAO = "serviço de cadastro dos pedidos de contato (quero ser aluno)"
VERSAO = "1.0"

SERVIDOR_BANCO = os.environ["BANCO_SERVIDOR"]
USUARIO_BANCO = os.environ["BANCO_USUARIO"]
SENHA_BANCO = os.environ["BANCO_SENHA"]
NOME_BANCO = os.environ["BANCO_NOME"]

def get_conexao_bd():
    return mysql.connect(host=SERVIDOR_BANCO, user=USUARIO_BANCO, password=SENHA_BANCO,
                         database=NOME_BANCO, charset="utf8mb4")

def responder(dados, status=200):
    return Response(json.dumps(dados), status=status, mimetype="application/json")

@servico.get("/info")
def get_info():
    return responder({"descricao": DESCRICAO, "versao": VERSAO})

@servico.post("/")
def enviar_contato():
    corpo = request.get_json(silent=True) or {}
    campo = lambda nome: str(corpo.get(nome) or "").strip() or None

    nome, email, telefone = campo("nome"), campo("email"), campo("telefone")
    if not (nome and email and telefone):
        return responder({"erro": "informe nome, e-mail e telefone"}, 400)

    conexao = get_conexao_bd()
    cursor = conexao.cursor()
    try:
        cursor.execute(
            """
INSERT INTO contatos (nome, email, telefone, plano, mensagem, data)
VALUES (%s, %s, %s, %s, %s, NOW())
            """,
            (nome, email, telefone, campo("plano"), campo("mensagem")),
        )
        conexao.commit()
        resultado = responder({"id": cursor.lastrowid}, 201)
    except mysql.Error as erro:
        conexao.rollback()
        servico.logger.error(erro)
        resultado = responder({"erro": "não foi possível salvar o contato"}, 500)

    cursor.close()
    conexao.close()

    return resultado

if __name__ == "__main__":
    servico.run(host="0.0.0.0")
