// expect: entry k1: urn "URN:NBN:fi:" is not a well-formed NBN
#import "/lib.typ": urn-bibtex
#urn-bibtex("@book{k0, urn = {URN:NBN:fi:x-1}}\n@book{k1, urn = {URN:NBN:fi:}}")
