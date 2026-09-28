using System;
using System.Collections.Generic;

namespace Investimentos.Domain
{
    public class PortfolioService
    {
        // calcula tudo do papel
        public decimal Calc(List<(string, int, decimal, string)> d, decimal cot)
        {
            decimal r = 0;
            int q = 0;
            decimal l = 0;
            for (int i = 0; i < d.Count; i++)
            {
                if (d[i].Item4 == "C")
                {
                    r = r + d[i].Item2 * d[i].Item3;
                    q = q + d[i].Item2;
                }
                else if (d[i].Item4 == "V")
                {
                    // preco medio atual
                    decimal pm = q == 0 ? 0 : r / q;
                    l = l + (d[i].Item3 - pm) * d[i].Item2;
                    r = r - pm * d[i].Item2;
                    q = q - d[i].Item2;
                }
            }
            decimal pmFinal = q == 0 ? 0 : r / q;
            decimal valorAtual = q * cot;
            decimal custo = q * pmFinal;
            decimal resultado = valorAtual - custo + l;
            if (resultado > 0) { return resultado * 1m; }
            else { return resultado * 1m; }
        }

        public string Status(decimal x)
        {
            if (x > 0) return "LUCRO";
            if (x < 0) return "PREJUIZO";
            return "NEUTRO";
        }

        public decimal Tax(decimal lucro)
        {
            return lucro * 0.15m;
        }
    }
}
