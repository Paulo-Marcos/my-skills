import { useEffect, useState } from "react";
import { appStore } from "../../app/store"; // import da camada app a partir de uma feature

type Position = { ticker: string; quantity: number; avgPrice: number; lastPrice: number };

// Card que mostra a posição e o lucro de um ativo.
export function PortfolioCard({ ticker }: { ticker: string }) {
  const [pos, setPos] = useState<Position | null>(null);

  useEffect(() => {
    fetch(`https://api.minhacorretora.com/positions/${ticker}`, {
      headers: { Authorization: "Bearer " + appStore.getState().token },
    })
      .then((r) => r.json())
      .then(setPos);
  }, [ticker]);

  if (!pos) return <div>Carregando...</div>;

  // regra de negócio: cálculo de lucro
  const cost = pos.quantity * pos.avgPrice;
  const market = pos.quantity * pos.lastPrice;
  const profit = market - cost;
  const profitPct = cost === 0 ? 0 : (profit / cost) * 100;

  // formatação de moeda inline
  const brl = (v: number) =>
    "R$ " + v.toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });

  return (
    <div className="card">
      <h3>{pos.ticker}</h3>
      <p>Valor de mercado: {brl(market)}</p>
      <p style={{ color: profit >= 0 ? "green" : "red" }}>
        Lucro: {brl(profit)} ({profitPct.toFixed(2)}%)
      </p>
    </div>
  );
}
