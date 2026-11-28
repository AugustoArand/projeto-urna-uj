# Idempotente: pode rodar a cada deploy sem duplicar registros.
[
  { numero: "13", nome: "Ana Souza", partido: "PDA", vice: "Carlos Lima" },
  { numero: "22", nome: "Bruno Ferreira", partido: "PNC", vice: "Daniela Rocha" },
  { numero: "45", nome: "Camila Oliveira", partido: "PSL", vice: "Eduardo Martins" },
  { numero: "77", nome: "Diego Santos", partido: "PVA", vice: "Fernanda Alves" }
].each do |dados|
  Candidato.find_or_create_by!(numero: dados[:numero]) do |candidato|
    candidato.assign_attributes(dados)
  end
end
