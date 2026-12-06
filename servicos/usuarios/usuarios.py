from flask import Flask, Response, request
import mysql.connector as mysql
import json
import os

servico = Flask("usuarios")

DESCRICAO = "serviço de login dos alunos"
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

@servico.post("/login")
def login():
    corpo = request.get_json(silent=True) or {}

    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        "SELECT login, nome, plano FROM usuarios WHERE login = %s AND senha = SHA2(%s, 256)",
        (str(corpo.get("login", "")), str(corpo.get("senha", ""))),
    )
    usuario = cursor.fetchone()

    cursor.close()
    conexao.close()

    if usuario is None:
        return responder({"erro": "usuário ou senha inválidos"}, 401)

    return responder(usuario)

if __name__ == "__main__":
    servico.run(host="0.0.0.0")
