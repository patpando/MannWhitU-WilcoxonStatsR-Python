import scipy.stats as stats

# Define the arrays for each strain
BaseStrain = [ 4, 6, 8, 1]  # Example values

TestStrain1 = [1, 0, 8, 4]  # Example values
TestStrain2 = [ 2, 5, 7, 1]  # Example values

# Define the strains to compare
strains = [TestStrain1, TestStrain2]
strain_names = ['TestStrain1', 'TestStrain2']

# Run the Mann-Whitney U test for each strain
for strain, name in zip(strains, strain_names):
    statistic, p_value = stats.mannwhitneyu(BaseStrain, strain, alternative='two-sided')
    print(f"Strain: {name}")
    print(f"Mann-Whitney U statistic: {statistic}")
    print(f"p-value: {p_value}")
    print("\n")