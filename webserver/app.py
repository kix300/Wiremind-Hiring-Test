from flask import Flask, request, Response

app = Flask(__name__)

def text(body, status=200):
    return Response(body, status=status, mimetype="text/plain")

@app.get("/hello")
def hello():
    firstname = request.args.get("firstname")
    lastname = request.args.get("lastname")
    if not firstname or not lastname:
        return text("Missing firstname or lastname\n", 400)
    return text(f"Hello world, {firstname} {lastname}!\n")

@app.get("/healthz")
def healthz():
    return text("ok\n")
