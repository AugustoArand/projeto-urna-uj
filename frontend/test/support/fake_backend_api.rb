# Substitui o BackendApi nos testes, simulando as respostas da API em memória.
class FakeBackendApi
  Resposta = BackendApi::Resposta
  CANDIDATOS = [
    { "numero" => "13", "nome" => "Ana Souza", "partido" => "PDA", "vice" => "Carlos Lima" },
    { "numero" => "22", "nome" => "Bruno Ferreira", "partido" => "PNC", "vice" => nil }
  ].freeze

  class << self
    attr_accessor :eleitores, :votos, :fora_do_ar

    def reiniciar!
      self.eleitores = {}
      self.votos = []
      self.fora_do_ar = false
    end
  end

  def initialize(token: nil)
    raise BackendApi::Indisponivel, "fora do ar" if self.class.fora_do_ar

    @token = token
  end

  def cadastrar_eleitor(dados)
    return Resposta.new(status: 422, corpo: { "erros" => ["CPF é inválido"] }) if dados["cpf"].to_s.length < 11

    token = "token-#{dados['cpf']}"
    self.class.eleitores[token] = { "nome" => dados["nome"], "cpf" => dados["cpf"], "senha" => dados["password"], "votou" => false }
    Resposta.new(status: 201, corpo: { "token" => token, "eleitor" => publico(token) })
  end

  def login(cpf:, password:)
    token, = self.class.eleitores.find { |_, e| e["cpf"] == cpf && e["senha"] == password }
    return Resposta.new(status: 401, corpo: { "erro" => "CPF ou senha incorretos" }) unless token

    Resposta.new(status: 200, corpo: { "token" => token, "eleitor" => publico(token) })
  end

  def eleitor
    return nao_autorizado unless atual

    Resposta.new(status: 200, corpo: { "eleitor" => publico(@token) })
  end

  def candidatos = Resposta.new(status: 200, corpo: { "cargo" => "Presidente", "candidatos" => CANDIDATOS })

  def votar(numero: nil, branco: false)
    return nao_autorizado unless atual
    return Resposta.new(status: 409, corpo: { "erro" => "Este eleitor já votou" }) if atual["votou"]

    atual["votou"] = true
    atual["votou_em"] = Time.current.iso8601
    self.class.votos << (branco ? :branco : numero)
    Resposta.new(status: 201, corpo: { "mensagem" => "Voto registrado com sucesso" })
  end

  def resultados
    Resposta.new(status: 200, corpo: {
      "cargo" => "Presidente", "total_votos" => 3, "brancos" => 1, "nulos" => 0,
      "eleitores_cadastrados" => 5, "eleitores_que_votaram" => 3,
      "candidatos" => [CANDIDATOS[0].merge("votos" => 2), CANDIDATOS[1].merge("votos" => 0)]
    })
  end

  private

  def atual = self.class.eleitores[@token]
  def nao_autorizado = Resposta.new(status: 401, corpo: { "erro" => "Sessão inválida" })
  def publico(token) = self.class.eleitores[token].slice("nome", "votou", "votou_em")
end
