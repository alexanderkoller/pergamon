#let development = sys.inputs.at("edition") == "dev"
#let pkg = toml("../typst.toml").package
#show v: none
#show h: none
#show align: it => it.body
#show place: none
#show link: it => {
  let prefix = pkg.repository + "/blob/"
  if not development and type(it.dest) == str and it.dest.starts-with(prefix + "main/") {
    link(it.dest.replace(prefix + "main/", prefix + pkg.version + "/"), it.body)
  } else { it }
}
#include "../pergamon.typ"
