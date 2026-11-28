module ValidacaoDocumentos
  module_function

  def cpf_valido?(cpf)
    digitos = cpf.to_s.gsub(/\D/, "")
    return false unless digitos.length == 11
    return false if digitos.chars.uniq.size == 1

    numeros = digitos.chars.map(&:to_i)
    [9, 10].all? do |tamanho|
      soma = numeros.first(tamanho).each_with_index.sum { |n, i| n * (tamanho + 1 - i) }
      digito = (soma * 10) % 11 % 10
      digito == numeros[tamanho]
    end
  end

  def titulo_valido?(titulo)
    titulo.to_s.gsub(/\D/, "").match?(/\A\d{12}\z/)
  end
end
