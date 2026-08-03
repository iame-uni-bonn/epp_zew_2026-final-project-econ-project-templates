# Final Assignment

This is my submission to the Effective Programming for Economists Course. As I have
spent enough time fighting dependency hell, I highly appreciate the provided template,
introduction and opportunity to try some first steps.

## Selected Project

I selected a project I am currently working on. While it might not be the most ideal for
demonstration purposes, it's the most practically useful for me at this point and
allowed me to test out the template's features and their adaptability to my specific
usecases.

Please read more about the project in paper.pdf

## Getting the raw data

This project uses raw DHS (Demographic and Health Surveys) country files, which are not
included in this repository. DHS microdata is available for free, but only after
registering for access on the
[DHS Program website](https://dhsprogram.com/data/available-datasets.cfm) and agreeing
to their data-use terms, which do not permit redistributing the raw files. The files are
also far too large to store in git sensibly.

If you want to run this project, you can register for and download the relevant country
DHS files yourself from the
[DHS Program website](https://dhsprogram.com/data/available-datasets.cfm). You would
have to place each country's individual recode (IR) file at
`src/mcp_project/data/DHS/{country_code}.dta` and rename them with their country code
and DHS wave. The expected country codes are listed in
`src/mcp_project/data_management/aid_dependency.py`.

Disclaimer: I used AI to explore the capabilities of the template and help with writing
code.

I have been playing around a lot in this template to see how it works in general, what I
can do and just testing things out, so I hope I deleted all redundant or testing files
in this version. Since I can't put the relevant files into the project, I hope
everything works and is reproducible not only on my device, but on others as well.

Frankly, I am sure that I have not yet explored all the possibilities with this
template. Especially everything to do with the hooks is not yet something I familiarised
myself enough with.
