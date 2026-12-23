"""Exact discrete outcomes in abstract units. No live odds, prices, account or API."""
from fractions import Fraction as F
from math import comb
from collections import defaultdict

# A fixed 20% high outcome; the low and high outcomes scale together.
# A unit price of 100 is an index, NOT a proposed case price.
def experiment(a, b, n=20):
    price = 100
    # Unconstrained gross value after n immediate sales at 100% RAP.
    wealth = {a * (n-k) + b * k - n * price: F(comb(n, k) * (4 ** (n-k)), 5**n)
              for k in range(n+1)}
    assert sum(wealth.values()) == 1
    mean = sum(value * p for value,p in wealth.items())
    assert mean == n * (F(4*a+b,5) - price)
    profit = sum(p for value,p in wealth.items() if value > 0)
    # Liquidity model: starts at 3 prices, no clicks or top-ups.
    # A player with insufficient liquid funds before any open cannot complete all n.
    mass = {price*3: F(1)}
    for _ in range(n):
        following = defaultdict(F)
        for bank, p in mass.items():
            if bank >= price:
                following[bank-price+a] += p * F(4,5)
                following[bank-price+b] += p * F(1,5)
        mass = following
    complete = sum(mass.values())
    return mean/n, profit, complete


if __name__ == "__main__":
    print("Synthetic 20 opens; price index=100, wallet=300, 80/20 low/high RAP; no top-ups")
    for low, high in [(50,200),(60,240),(65,260),(50,300),(90,140)]:
        net, profit, complete = experiment(low,high)
        print(f"RAP {low}/{high} | expected net/open {float(net):+.2f} | "
              f"fully-funded P(positive net) {float(profit):.2%} | "
              f"wallet-limited P(finish 20) {float(complete):.2%}")
    print("QA exception D01 Script: 80 - 25 = +55 per cycle; never a production table.")

