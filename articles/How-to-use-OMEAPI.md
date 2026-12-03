# Introduction to OMEAPI

``` r

library(OMEAPI)
```

**This article explains how to use the OMEAPI R package to connect to
and pull data from DOME.**

The OMEAPI package provides an interface between R and the Data Platform
for the Observatory for Mathematical Education (DOME). The package
covers all DOME API endpoints and handles the underlying data requests
for you.

------------------------------------------------------------------------

## Authentication

DOME requires you to have your own API token which gives access to data,
it is basically a key that allows you to get data from DOME.

The
[`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md)
function within the package can walk you through obtaining your own
token and storing it locally.

``` r

OMEAPI::cs_use_token()
```

Once you have stored your token, the functions within OMEAPI will
default to using this token, so you shouldn’t need to think about it
again (at least until it expires).

You can pass your token directly to each function via the token
parameter, as shown below. However, it is generally easier (and better
practice) to configure your token once using
[`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md).

``` r

# Not recommended for day-to-day use
schools = cs_schools(token = "ENTER_TOKEN_HERE")
```

**Keep your token private.** In particular, please don’t commit it to
GitHub, include it in shared R scripts or send it around in emails. It
is your token for a reason.

------------------------------------------------------------------------

## Overview of available features

The functions within OMEAPI broadly fall into three groups:

- Query survey information and survey responses
  (e.g. [`cs_surveys()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md)
  and
  [`cs_surveys_responses()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md)).
- Query information on schools, classes, students, teachers and parents
  (e.g. [`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md)
  and
  [`cs_parents()`](https://jake-powell.github.io/OMEAPI/reference/cs_parents.md)).
- Query meta-information held within DOME
  (e.g. [`cs_school_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md),
  [`cs_cohorts()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  and
  [`cs_response_value_groups()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)).

A full list of available functions can be found in the [function
reference](https://jake-powell.github.io/OMEAPI/reference/index.md).

------------------------------------------------------------------------

## Querying school information

### Getting school information

The
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md)
function is used to retrieve information on schools held within DOME.

``` r

# Get all schools
schools = cs_schools()
```

If you are only interested in a particular school, you can pass its
establishment Identifier (`EST_ID`) to the function.

``` r

# Get information on school 001
school = cs_schools(id = "001")
```

Note that establishment IDs should be treated as character strings
rather than numeric values to preserve leading zeros, otherwise the
function may fail.

### Getting class, student, parent and teacher information

By default,
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md)
only returns school-level information. If you want information on the
classes, students, parents and/or teachers associated with a school, you
can use the `include` parameter.

``` r

# Get schools and their associated classes
schools = cs_schools(include = "class")

# Get schools, classes, students and their associated parents
schools = cs_schools(include = c("class", "student"))

# Get schools, classes and teachers
schools = cs_schools(include = c("class", "teacher"))

# Get everything associated with schools
schools = cs_schools(
  include = c("class", "student", "teacher")
)
```

It is worth understanding how this information is structured within
DOME:

    School
      |
      +-- Class
            |
            +-- Students
            |     |
            |     +-- Parents
            |
            +-- Teachers

Classes are nested within schools, students and teachers are nested
within classes, and parents are nested within students.

Therefore, if you want student or teacher information, you must also
include `"class"`. Asking DOME for students without their associated
classes won’t provide much.

Parent information is automatically included when requesting student
information, so there is no need to specify parents within the `include`
parameter.

Note that not all parents within DOME are linked to a student or school.
If you want to retrieve information on all parents, rather than just
those associated with students within schools, you will need to use
[`cs_parents()`](https://jake-powell.github.io/OMEAPI/reference/cs_parents.md).

### Dealing with nested data

If you have pulled school information with associated classes, students
or teachers, you may notice that some columns contain data frames rather
than individual values.

This is because the returned data retains the nested structure of the
information within DOME.

Whilst this structure is useful for storing related information, it
isn’t necessarily the most convenient structure for exploration or
analysis.

To remove the nested structure, you can set `flatten = TRUE`.

``` r

# Get a flat data frame of students and their associated classes
students = cs_schools(
  include = c("class", "student"),
  flatten = TRUE
)
```

Alternatively, if you have already pulled the data, you can flatten it
afterwards using
[`flatten_df()`](https://jake-powell.github.io/OMEAPI/reference/flatten_df.md).

``` r

schools = cs_schools(
  include = c("class", "student")
)

students = flatten_df(schools)
```

Column names generated when flattening the data are prefixed with the
name of their parent column, separated by `__`. This helps distinguish
between columns that originally had the same name but came from
different parts of the nested data.

#### A note on flattening students and teachers

If you include both students and teachers and flatten the returned data,
you may end up with more rows than you were expecting.

For example, a class with 30 students and two teachers will produce 60
rows when both are flattened. Each student will be associated with each
teacher within that class.

------------------------------------------------------------------------

## Querying parent information

Information on parents held within DOME can be retrieved using
[`cs_parents()`](https://jake-powell.github.io/OMEAPI/reference/cs_parents.md),
Unlike
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md),
this also includes parents who are not linked to a student or school
within DOME.

``` r

# Get all parents
parents = cs_parents()

# Get a flat data frame of parent information
parents_flat = cs_parents(flatten = TRUE)
```

As with
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md),
you can retrieve information for a particular parent by supplying their
ID.

``` r

parent = cs_parents(id = "PARENT_ID")
```

The `flatten` parameter works in the same way as it does for
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md).

------------------------------------------------------------------------

## Querying survey information

### Finding a survey

Before pulling survey responses, you will generally need to identify
which survey you are interested in.

The
[`cs_surveys()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md)
function returns information on the surveys held within DOME.

``` r

# Get all surveys
surveys = cs_surveys()

# View survey IDs and names
surveys[, c("id", "name")]
```

You can also retrieve information on an individual survey using its
survey ID.

``` r

survey = cs_surveys(id = surveys$id[1])
```

If you are only interested in surveys associated with a particular
cohort, you can use the `cohortId` parameter to filter by cohort.

``` r

surveys = cs_surveys(cohortId = 1)
```

If you don’t know the cohort ID, you can find this using
[`cs_cohorts()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md).

### Pulling survey responses

Once you have identified the survey you are interested in, you can
retrieve its responses using
[`cs_surveys_responses()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md).

You can identify the survey using either its ID or its name.

``` r

# Pull survey responses using the survey ID
responses = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric()
)

# Pull survey responses using the survey name
responses = cs_surveys_responses(
  name = surveys$name[1]
)
```

Survey names are matched without considering capitalisation.

If both `id` and `name` are supplied, the ID takes precedence.

### Filtering survey responses

You don’t necessarily need to pull every response to a survey.

The
[`cs_surveys_responses()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md)
function allows you to filter responses using the following parameters:

| Parameter       | Description                   |
|-----------------|-------------------------------|
| `respondentIds` | IDs of particular respondents |
| `teacherIds`    | IDs of particular teachers    |
| `schoolIds`     | IDs of particular schools     |
| `classIds`      | IDs of particular classes     |

You can supply either a single ID or a vector of IDs.

``` r

# Pull survey responses for a particular school
responses = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  schoolIds = "001"
)

# Pull survey responses for several schools
responses = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  schoolIds = c("001", "002", "003")
)
```

Where possible, it is better to filter the data when making the request
rather than pulling everything from DOME and filtering it afterwards.

There is little point in pulling several thousand records if you are
only interested in ten of them.

### Survey response formats

Survey responses can be returned in three different formats using the
`output_type` parameter:

- `"original"`: The original nested structure of the data returned from
  DOME.
- `"long"`: Each row represents a response to an individual question.
- `"wide"`: Each row represents a person’s response, with each question
  as a separate column.

By default, responses are returned in wide format, as this is likely to
be the most useful format for most users.

``` r

# Original format
responses_original = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  output_type = "original"
)

# Long format
responses_long = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  output_type = "long"
)

# Wide format
responses_wide = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  output_type = "wide"
)
```

To illustrate the difference, consider two respondents answering three
questions.

#### Long format

| Respondent | Question                                         | Response |
|------------|--------------------------------------------------|----------|
| P001       | Is Jake wonderful?                               | Agree    |
| P001       | Is Jake someone we’d like to go to the pub with? | Disagree |
| P001       | Is Jake’s real first name Jacob?                 | Agree    |
| P002       | Is Jake wonderful?                               | Agree    |
| P002       | Is Jake someone we’d like to go to the pub with? | Agree    |
| P002       | QIs Jake’s real first name Jacob?                | Disagree |

#### Wide format

| Respondent | Is Jake wonderful? | Is Jake someone we’d like to go to the pub with? | Is Jake’s real first name Jacob? |
|----|----|----|----|
| P001 | Agree | Disagree | Agree |
| P002 | Agree | Agree | Disagree |

Both contain the same information, just structured differently.

Long format is generally useful when working across questions, whereas
wide format is generally useful when working across individuals or
looking at relationships between responses to different questions.

------------------------------------------------------------------------

## Querying meta-information

Alongside information on schools and surveys, DOME holds a number of
other pieces of information that are used to describe or categorise the
data.

These can be queried using the following functions:

| Function | Information returned |
|----|----|
| [`cs_cohorts()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | Cohorts |
| [`cs_academic_years()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | Academic years |
| [`cs_school_years()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | School years |
| [`cs_school_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | School types |
| [`cs_person_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | Person types |
| [`cs_response_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | Survey response types (defunct) |
| [`cs_response_value_groups()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md) | Survey response value groups (defunct) |

Each of these functions can be called without supplying any additional
parameters.

``` r

cohorts = cs_cohorts()
academic_years = cs_academic_years()
school_years = cs_school_years()
school_types = cs_school_types()
person_types = cs_person_types()
response_types = cs_response_types()
response_value_groups = cs_response_value_groups()
```

These functions are might be useful when trying to work out what a
particular ID actually corresponds to.

------------------------------------------------------------------------

## Pulling larger amounts of data

### Pagination

When querying DOME, data may be returned across multiple pages rather
than in a single response.

For example, if you request 5,000 records and DOME returns 1,000 records
per request, five requests will need to be made to retrieve all the
data.

OMEAPI handles this process (known as pagination) automatically and
combines the responses into a single data frame.

In most cases, you don’t need to worry about this.

For functions such as
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md),
[`cs_parents()`](https://jake-powell.github.io/OMEAPI/reference/cs_parents.md)
and
[`cs_surveys_responses()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md),
you can control the number of records requested per page using the
`pageSize` parameter, which defaults to 1,000.

``` r

# Request up to 2,000 records per page
schools = cs_schools(pageSize = 2000)
```

Increasing the page size may reduce the number of requests that need to
be made, but it doesn’t necessarily mean the data will be retrieved more
quickly.

### Limiting the number of records

If you are exploring the data or developing some code, you probably
don’t need to pull the entire data set every time (this may be time
consuming).

The `n` parameter allows you to limit the number of records returned by
OMEAPI without having to pull the entire dataset.

``` r

# Pull a maximum of 100 school records
schools = cs_schools(n = 100)

# Pull a maximum of 100 parent records
parents = cs_parents(n = 100)

# Pull a maximum of 100 survey response records
responses = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  n = 100
)
```

Note that `n` limits the number of records retrieved from the API,
rather than the number of rows in the final data frame.

If the data are subsequently flattened or converted to long format, the
resulting data frame may contain more than `n` rows.

Also, the records returned are not a random sample of the data. They are
simply the first `n` records returned by DOME.

### Progress reporting

If you are pulling a large amount of data, you may find yourself
wondering whether R is actually doing anything.

Setting `verbose = TRUE` displays a progress bar whilst the data are
being retrieved.

``` r

schools = cs_schools(
  include = c("class", "student"),
  verbose = TRUE
)
```

For example, when pulling survey responses:

``` r

responses = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric(),
  verbose = TRUE
)
```

This is particularly useful when retrieving data from larger surveys.
Note that the progress bar only updates once a page of data has been
retrieved. The larger the `pageSize`, the longer you may have to wait
between updates. So, just because the progress bar hasn’t moved for a
while doesn’t mean you need to aggressively restart/terminate R.

------------------------------------------------------------------------

## Working with data from DOME

A typical workflow might involve pulling information on survey responses
and either analysing individual surveys or joining them together.

For example, you may be interested in linking students’ responses to a
survey with their teachers’ responses to a pedagogy survey.

``` r

# Find the survey we are interested in
surveys = cs_surveys()

# Get survey responses for the first survey, assume student survey
survey_1 = cs_surveys_responses(
  id = surveys$id[1] |> as.numeric()
)

# Get survey responses for the second survey, assume pedagogy
survey_2 = cs_surveys_responses(
  id = surveys$id[2] |> as.numeric()
)

# Join the pedagogy and student surveys.
responses = dplyr::left_join(
  survey_1,
  survey_2,
  by = "CLASS_ID"
)
```

This assumes that the student survey and pedagogy survey both contain
`CLASS_ID`, allowing us to link responses at the class level. Depending
on the surveys you want to join, it may be possible to join them
directly (as in the example above), or you may need to obtain additional
linking information using
[`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md).

It is worth considering what each row represents in the two data frames
before joining them together. For example, if multiple teachers have
completed a pedagogy survey for the same class, joining the data in this
way may result in multiple rows per student.

Depending on what you are interested in analysing, you may need to do
some additional processing before joining the data. As with flattening
data, more rows doesn’t necessarily mean more students.

The identifier you use to link data will depend on the level at which
you want to link the information.

| Identifier | Level at which data can be linked |
|------------|-----------------------------------|
| `OME_ID`   | Individual                        |
| `CLASS_ID` | Class                             |
| `EST_ID`   | Establishment                     |

Note that these identifiers may not be available in every survey, as
different surveys are targeting different groups.

OMEAPI is primarily concerned with getting the data out of DOME and into
R in a useful format. What you do with the data afterwards is largely up
to you.

It is, however, sensible to only request data from DOME that are
relevant to your current project. Just because you can pull everything
from DOME doesn’t mean you should.

------------------------------------------------------------------------

## Saving data for later use

If you are developing some analysis using data from DOME, you probably
don’t need to pull the same data every time you run your script - this
will be time consuming as well as annoying.

Where appropriate, you can save the data as an RDS file and load it
again when needed.

``` r

# Pull data from DOME
schools = cs_schools()

# Save the data
saveRDS(schools, "schools.rds")

# Load the data at a later date
schools = readRDS("schools.rds")
```

Using an RDS file rather than a CSV file allows you to retain the
original structure of the data, including any nested data frames.

Do bear in mind that the data you have saved won’t magically update when
changes are made within DOME - such as withdrawn students. If you need
the latest data, you will need to pull it again.

Any data saved locally should be stored in an appropriate location and
in accordance with the relevant data management procedures.

------------------------------------------------------------------------

## Troubleshooting

There are a few things worth checking if you encounter an error when
using OMEAPI:

- Have you configured your API token using
  [`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md)?
- Is your API token still valid?
- Do you have permission to access the information you are requesting?
- Have you supplied the correct survey, school or other ID?
- Are you using the latest version of OMEAPI?

You can check which version of the package you are using with:

``` r

packageVersion("OMEAPI")
```

To install the latest version of the package from GitHub:

``` r

remotes::install_github("Jake-Powell/OMEAPI")
```

If you are still having issues, please get in touch.

It is generally helpful if you can provide the function you were
running, the parameters you supplied and the error message you received.

Please don’t include your API token or any personal data retrieved from
DOME when reporting an issue.

------------------------------------------------------------------------

## Further information

Further information on each function, including its available parameters
and examples, can be found in the [function
reference](https://jake-powell.github.io/OMEAPI/reference/index.md).

For queries relating to DOME or access to the API, please contact
<mathsobservatory@nottingham.ac.uk>.
