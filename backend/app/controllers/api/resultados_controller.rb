module Api
  class ResultadosController < ApplicationController
    # GET /api/resultados — apuração
    def index
      contagem = Voto.nominal.group(:candidato_id).count
      candidatos = Candidato.order(:numero).map do |candidato|
        candidato.as_json.merge(votos: contagem.fetch(candidato.id, 0))
      end

      render json: {
        cargo: "Presidente",
        total_votos: Voto.count,
        brancos: Voto.branco.count,
        nulos: Voto.nulo.count,
        eleitores_cadastrados: Eleitor.count,
        eleitores_que_votaram: Eleitor.where.not(votou_em: nil).count,
        candidatos: candidatos.sort_by { |c| -c[:votos] }
      }
    end
  end
end
