from flask import Flask, Response
import mysql.connector as mysql
import json
import os

servico = Flask("planos")

DESCRICAO = "serviço de listagem dos planos da escola"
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

@servico.get("/")
def get_planos():
    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        """
SELECT id, nome, aulas_por_semana AS aulasPorSemana, CAST(preco AS DOUBLE) AS preco, descricao, destaque
FROM planos
ORDER BY preco
        """
    )
    planos = cursor.fetchall()

    cursor.close()
    conexao.close()

    for plano in planos:
        plano["destaque"] = bool(plano["destaque"])

    return responder(planos)

if __name__ == "__main__":
    servico.run(host="0.0.0.0")
