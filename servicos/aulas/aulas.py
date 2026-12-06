from datetime import datetime

from flask import Flask, Response, request
import mysql.connector as mysql
from mysql.connector.constants import ClientFlag
import json
import os

servico = Flask("aulas")

DESCRICAO = "serviço de listagem, agendamento, confirmação e cancelamento de aulas"
VERSAO = "1.0"

SERVIDOR_BANCO = os.environ["BANCO_SERVIDOR"]
USUARIO_BANCO = os.environ["BANCO_USUARIO"]
SENHA_BANCO = os.environ["BANCO_SENHA"]
NOME_BANCO = os.environ["BANCO_NOME"]

SQL_AULA = "SELECT id, titulo, DATE_FORMAT(data, '%Y-%m-%dT%T') AS data, status FROM aulas"

def get_conexao_bd():
    return mysql.connect(host=SERVIDOR_BANCO, user=USUARIO_BANCO, password=SENHA_BANCO,
                         database=NOME_BANCO, charset="utf8mb4", client_flags=[ClientFlag.FOUND_ROWS])

def responder(dados, status=200):
    return Response(json.dumps(dados), status=status, mimetype="application/json")

@servico.get("/info")
def get_info():
    return responder({"descricao": DESCRICAO, "versao": VERSAO})


@servico.get("/<string:usuario>")
def get_aulas(usuario):
    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        SQL_AULA + " WHERE usuario = %s AND status <> 'cancelada' ORDER BY data", (usuario,)
    )
    aulas = cursor.fetchall()

    cursor.close()
    conexao.close()

    return responder(aulas)


@servico.post("/<string:usuario>")
def agendar_aula(usuario):
    corpo = request.get_json(silent=True) or {}
    titulo = str(corpo.get("titulo", "")).strip()

    try:
        data = datetime.fromisoformat(corpo["data"])
    except (KeyError, TypeError, ValueError):
        return responder({"erro": "data inválida"}, 400)

    if not titulo:
        return responder({"erro": "informe o título da aula"}, 400)

    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    try:
        cursor.execute(
            "INSERT INTO aulas (usuario, titulo, data) VALUES (%s, %s, %s)",
            (usuario, titulo, data),
        )
        conexao.commit()

        cursor.execute(SQL_AULA + " WHERE id = %s", (cursor.lastrowid,))
        resultado = responder(cursor.fetchone(), 201)
    except mysql.Error as erro:
        conexao.rollback()
        servico.logger.error(erro)
        resultado = responder({"erro": "não foi possível agendar a aula"}, 500)

    cursor.close()
    conexao.close()

    return resultado

@servico.put("/<string:usuario>/<int:aula>/confirmar")
def confirmar_presenca(usuario, aula):
    return mudar_status(usuario, aula, "confirmada")

@servico.put("/<string:usuario>/<int:aula>/cancelar")
def cancelar_aula(usuario, aula):
    return mudar_status(usuario, aula, "cancelada")

def mudar_status(usuario, aula, status):
    return alterar(
        "UPDATE aulas SET status = %s WHERE id = %s AND usuario = %s AND status <> 'cancelada'",
        (status, aula, usuario),
    )

def alterar(sql, parametros):
    conexao = get_conexao_bd()
    cursor = conexao.cursor()
    try:
        cursor.execute(sql, parametros)
        conexao.commit()

        resultado = responder({"situacao": "ok"}) if cursor.rowcount else responder(
            {"erro": "aula não encontrada"}, 404
        )
    except mysql.Error as erro:
        conexao.rollback()
        servico.logger.error(erro)
        resultado = responder({"erro": "não foi possível alterar a aula"}, 500)

    cursor.close()
    conexao.close()

    return resultado

if __name__ == "__main__":
    servico.run(host="0.0.0.0")
