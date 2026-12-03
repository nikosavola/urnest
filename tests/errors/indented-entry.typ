// expect: entry second: urn "URN:NBN:fi:" is not a well-formed NBN
#import "/lib.typ": urn-bibtex
#urn-bibtex("@book{first, urn = {URN:NBN:fi:x-1}}\n  @book{second, urn = {URN:NBN:fi:}}")
