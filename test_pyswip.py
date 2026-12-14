from pyswip import Prolog

prolog = Prolog()
prolog.consult("boycott.pl")

print("--- check_product(coca_cola) ---")
for r in prolog.query("check_product(coca_cola, S, A, I)"):
    print(r)

print("--- sorted_products (first 5) ---")
for r in prolog.query("sorted_products(L)"):
    print(r["L"][:5])

print("--- data checks (should print nothing except hohos) ---")
print("bad alternatives:", list(prolog.query("bad_alternative(P, A)")))
print("no alternative  :", [r["P"] for r in prolog.query("no_alternative(P)")])
print("missing image   :", list(prolog.query("missing_image(P)")))
