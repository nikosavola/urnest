// expect: entry bad: urn "URN:NBN:fi:aalto 123" is not a well-formed NBN
#import "/lib.typ": urn-bibtex
#urn-bibtex("@book{bad, title = {T}, urn = {URN:NBN:fi:aalto 123}}")
