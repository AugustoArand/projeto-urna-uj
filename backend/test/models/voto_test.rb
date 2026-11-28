require "test_helper"

class VotoTest < ActiveSupport::TestCase
  setup { @eleitor = criar_eleitor }

  test "registra voto nominal e marca o eleitor" do
    voto = Voto.registrar!(eleitor: @eleitor, numero: "13")
    assert voto.nominal?
    assert_equal candidatos(:ana), voto.candidato
    assert @eleitor.reload.votou?
  end

  test "número inexistente vira voto nulo" do
    assert Voto.registrar!(eleitor: @eleitor, numero: "99").nulo?
  end

  test "registra voto em branco" do
    assert Voto.registrar!(eleitor: @eleitor, branco: true).branco?
  end

  test "impede que o eleitor vote duas vezes" do
    Voto.registrar!(eleitor: @eleitor, numero: "13")
    assert_raises(Voto::EleitorJaVotou) { Voto.registrar!(eleitor: @eleitor, numero: "22") }
    assert_equal 1, Voto.count
  end
end
