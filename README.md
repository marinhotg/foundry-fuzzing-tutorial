# foundry-fuzzing-tutorial

Material de apoio para o tutorial de **fuzzing de smart contracts com Foundry**, elaborado para a disciplina PCS3844 (Segurança da Informação) da Escola Politécnica da USP.

Este repositório contém três contratos propositalmente vulneráveis. O tutorial (documento LaTeX separado) guia o leitor a escrever, a partir do zero, os testes de fuzzing e invariantes que revelam cada bug.

## Pré-requisitos

- [Foundry](https://book.getfoundry.sh/) (`forge` >= 1.0)
- Solidity `^0.8.25` (gerenciado pelo Foundry)

## Uso

```bash
forge build
forge test
```

Na branch `main`, os arquivos em `test/` são esqueletos — compilam mas não exercitam nada. O leitor implementa os testes durante o tutorial.

A branch `with-tests` contém a solução de referência, incluindo handler para o teste de invariante:

```bash
git checkout with-tests
forge test
```

## Contratos alvo

- **`VulnerableVault.sol`** — vault simples de depósito e saque de ETH. Alvo de *stateless fuzzing*.
- **`ReentrancyVault.sol`** — vault vulnerável a reentrância clássica, acompanhado de um contrato `Attacker`. Alvo de teste com ator adversário.
- **`InvariantPool.sol`** — pool baseado em shares com depósito, saque e transferência. Alvo de *invariant / stateful fuzzing*.

## Aviso

Todo o código em `src/` é intencionalmente inseguro e serve exclusivamente para fins didáticos. **Não utilize em produção.**
