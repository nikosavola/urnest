// Properties of the resolver functions, over generated identifiers.
#import "/src/urn.typ": nbn-resolvers, resolve-urn, urn-of-link
#import "/tests/support/bib-gen.typ": *
#import "/tests/support/gen.typ": *

#forall("a link gives back its URN", nbn, u => expect(
  urn-of-link(resolve-urn(u.urn)),
  u.urn,
))

#forall("an NBN goes to the resolver of its country", nbn, u => expect(
  resolve-urn(u.urn),
  u.resolver + u.urn,
))

#forall("space around an NBN is ignored", nbn, u => expect(
  resolve-urn(" \t" + u.urn + "\n"),
  resolve-urn(u.urn),
))

#forall("the scheme and host may be in any case", nbn, u => expect(
  urn-of-link(upper(u.resolver) + u.urn),
  u.urn,
))

#forall("a link to another site shows no URN", nbn, u => expect(
  urn-of-link("https://example.com/" + u.urn),
  none,
))

#forall("a malformed NBN is not resolved", broken, bad => expect(resolve-urn(bad), none))
