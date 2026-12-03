// expect: entry k: urn "hello" is not a well-formed NBN
#import "/lib.typ": urn-bibtex
#urn-bibtex("@book{k, urn = {hello}}")
