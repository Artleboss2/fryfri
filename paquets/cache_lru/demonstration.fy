importer cache_lru

cache = cache_lru.CacheLRU(2)
cache.ranger("a", 1)
cache.ranger("b", 2)
affirmer(cache.obtenir("a") == 1)
cache.ranger("c", 3)
affirmer(non cache.contient("b"))
affirmer(cache.cles() == ["a", "c"])
stats = cache.statistiques()
affirmer(stats["evictions"] == 1)
affirmer(stats["succes"] == 1)

appels = [0]
def carre(x):
    appels[0] += 1
    retourner x * x

f = cache_lru.memoise(carre, 8)
affirmer(f(4) == 16)
affirmer(f(4) == 16)
affirmer(appels[0] == 1)
afficher("cache_lru :", cache, f(5), stats["taux_succes"])
