require "net/http"

# Cliente HTTP da API do backend. A URL vem de BACKEND_URL
# (no Railway, aponte para o domínio privado do serviço backend).
class BackendApi
  class Indisponivel < StandardError; end

  Resposta = Data.define(:status, :corpo) do
    def ok? = status.between?(200, 299)
    def nao_autorizado? = status == 401
    def conflito? = status == 409

    def erros
      Array(corpo["erros"].presence || corpo["erro"].presence || "Erro inesperado (#{status})")
    end
  end

  def self.base_url
    ENV.fetch("BACKEND_URL", "http://localhost:3001")
  end

  def initialize(token: nil)
    @token = token
  end

  def cadastrar_eleitor(dados) = post("/api/eleitores", eleitor: dados)
  def login(cpf:, password:) = post("/api/sessao", cpf: cpf, password: password)
  def eleitor = get("/api/eleitor")
  def candidatos = get("/api/candidatos")
  def votar(numero: nil, branco: false) = post("/api/votos", numero: numero, branco: branco)
  def resultados = get("/api/resultados")

  private

  def get(caminho)
    requisitar(Net::HTTP::Get.new(uri(caminho)))
  end

  def post(caminho, corpo)
    requisicao = Net::HTTP::Post.new(uri(caminho))
    requisicao.body = corpo.to_json
    requisitar(requisicao)
  end

  def uri(caminho)
    URI.join(self.class.base_url, caminho)
  end

  def requisitar(requisicao)
    requisicao["Content-Type"] = "application/json"
    requisicao["Accept"] = "application/json"
    requisicao["Authorization"] = "Bearer #{@token}" if @token.present?

    destino = requisicao.uri
    resposta = Net::HTTP.start(destino.hostname, destino.port, use_ssl: destino.scheme == "https",
                               open_timeout: 5, read_timeout: 10) { |http| http.request(requisicao) }

    Resposta.new(status: resposta.code.to_i, corpo: interpretar(resposta.body))
  rescue SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError => e
    Rails.logger.error("[BackendApi] #{requisicao.method} #{requisicao.path}: #{e.class} #{e.message}")
    raise Indisponivel, e.message
  end

  def interpretar(corpo)
    corpo.present? ? JSON.parse(corpo) : {}
  rescue JSON::ParserError
    {}
  end
end
