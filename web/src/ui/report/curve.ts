type Point = [x: number, y: number];

/** A smooth SVG path through every point that never rises above or dips below the data. */
export function curve(points: Point[]): string {
  const last = points.length - 1;
  const slope = (i: number) =>
    (points[i + 1][1] - points[i][1]) / (points[i + 1][0] - points[i][0]);
  const tangent = (i: number) => {
    if (i === 0) return slope(0);
    if (i === last) return slope(last - 1);
    const before = slope(i - 1);
    const after = slope(i);
    // Flat at peaks and valleys keeps the line inside the data.
    return before * after <= 0 ? 0 : (2 * before * after) / (before + after);
  };
  return points
    .map(([x, y], i) => {
      if (!i) return `M${x} ${y}`;
      const [px, py] = points[i - 1];
      const third = (x - px) / 3;
      return `C${px + third} ${py + tangent(i - 1) * third} ${x - third} ${y - tangent(i) * third} ${x} ${y}`;
    })
    .join(" ");
}
