#-- 1 using
import numpy as np, pandas as pd, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt; from scipy.integrate import solve_ivp
#-- 1 load
t = pd.read_csv("visit1.csv"); print(t)
#-- 2 describe
t.describe()
#-- 2 histogram
def histogram(t, bins, path): fig, ax = plt.subplots(); ax.hist(t.conc.dropna(), bins=bins); ax.set_xlabel("concentration (mg/L)"); fig.savefig(path); plt.close(fig)

#-- 2 save
histogram(t, 30, "hist.png")
#-- 3 the fit: a function
def fitdecay(d): k, c = np.polyfit(d.hour, np.log(d.conc), 1); return pd.Series({"c0": np.exp(c), "k": -k})

#-- 3 the fits
fits = t.dropna().groupby("group", sort=False)[["hour", "conc"]].apply(fitdecay); print(fits)
#-- 4 the right-hand side
def decay(t, u, k): return -k * u

#-- 4 the simulation: a function
def simulate(fits): return solve_ivp(decay, (0, 24), fits.c0.to_numpy(), args=(fits.k.to_numpy(),), dense_output=True)

#-- 4 solve
sol = simulate(fits); print(sol.y[:, -1])
#-- 5 the plot: a function
def fitplot(t, sol, path): fig, ax = plt.subplots(); [(ax.plot(d.hour, d.conc, ".", label=g), ax.plot(np.linspace(0, 24), sol.sol(np.linspace(0, 24))[i])) for i, (g, d) in enumerate(t.dropna().groupby("group", sort=False))]; ax.set_xlabel("hours"); ax.legend(); fig.savefig(path); plt.close(fig)

#-- 5 data and solution
fitplot(t, sol, "fit.png")
#-- 6 another right-hand side
def decay(t, u, k): return -k * u / (1 + u / 20)

#-- 6 solve again
sol = simulate(fits); print(sol.y[:, -1])
#-- 6 plot again
fitplot(t, sol, "fit.png")
#-- 6 more bins
histogram(t, 60, "hist.png")
#-- 7 one function of a path
def analyze(path): t = pd.read_csv(path); fits = t.dropna().groupby("group", sort=False)[["hour", "conc"]].apply(fitdecay); sol = simulate(fits); histogram(t, 60, "hist.png"); fitplot(t, sol, "fit.png"); print(fits.assign(after=sol.y[:, -1]))

#-- 7 it runs
analyze("visit1.csv")
#-- 8 the second file, the session
analyze("visit2.csv")
