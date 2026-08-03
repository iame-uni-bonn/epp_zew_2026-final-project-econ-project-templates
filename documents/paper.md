# EXAMPLE PROJECT

+++ {"part": "abstract"}

This is to test how the final pdf from this template would look like.

When I use this template, I will cite this item from the references:
{cite}`GaudeckerEconProjectTemplates`.

+++

```{raw} latex
\clearpage
```

The data set for the template project is taken from the
[DHS website](https://dhsprogram.com/data/available-datasets.cfm). The selected
countries are a tiny working example of the data I intend to eventually use.

I selected this project because I am actively working on it and it is thus most useful
for my current work. Unlike the template, I ended up incorporating a lot of stata code,
because that's what I had so far and what I will likely keep on using in the near
future. I wanted to see how well this template could still be useful in this case to
help me fight dependency hell and I am so far delighted with the outcomes. I had
struggled before with trying to find a balance between having one huge do file, which I
would then have to rerun do to some small changes anywhere, or many smaller ones, but
then having to remember which ones I need to rerun after changing something and which
ones I could leave as is. So for this project, I tried to split the tasks into small do
files doing one thing or working on one specific aspect at a time and letting pytask do
all the rest of the work.

In addition to letting the template handle and keep track of my do files, I also wanted
to try using python directly for some data generation and management. For this, and
demonstration purposes, as it will work slightly differently in the final project, I set
up some supplementary files.

Though the project is far from any writing stage, I wanted to test out the automatic
output functionality of the template. I generated {ref}`tab:dependency_summary` to test
this feature. It just illustrates some summary statistics, split by the eventual
treatment variable.

````{table} Summary statistics by treatment group
---
label: tab:dependency_summary
align: center
---
```{include} tables/dependency_summary.md
```

````

You can feel free to take a look at the do files, but since this is not directly tied to
the course or the template itself, I don't expect any feedback on that part.

```{bibliography}
```
