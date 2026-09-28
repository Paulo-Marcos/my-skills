import React, { useEffect, useState } from 'react';

export function PositionCard({ tk, pct }: { tk: string; pct: boolean }) {
  const [d, setD] = useState<any>(null);

  useEffect(() => {
    fetch('/api/positions/' + tk)
      .then((r) => r.json())
      .then((x) => setD(x));
  }, [tk]);

  if (!d) return <div>...</div>;

  return (
    <div className="card">
      <span>{d.t}</span>
      <span
        style={{
          color: d.r > 0 ? 'green' : d.r < 0 ? 'red' : 'gray',
        }}
      >
        {pct
          ? (d.r / d.c * 100).toFixed(2) + '%'
          : 'R$ ' + d.r.toFixed(2)}
      </span>
      <span
        style={{
          color: d.r2 > 0 ? 'green' : d.r2 < 0 ? 'red' : 'gray',
        }}
      >
        {pct
          ? (d.r2 / d.c * 100).toFixed(2) + '%'
          : 'R$ ' + d.r2.toFixed(2)}
      </span>
    </div>
  );
}
