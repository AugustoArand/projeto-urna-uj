# Plurais em português usados pelos models e rotas.
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.irregular "eleitor", "eleitores"
  inflect.irregular "sessao", "sessoes"
end
