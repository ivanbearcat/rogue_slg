## ADDED Requirements

### Requirement: Random base score initialization
The system SHALL initialize the base scores for dice points 1-6 by randomly distributing 60 total points, with each point's base score in the range [5, 15].

#### Scenario: Normal game start initializes random base scores
- **WHEN** a new game starts
- **THEN** the system assigns base scores to all 6 dice points (1-6) such that the sum equals exactly 60 and each individual score is between 5 and 15 inclusive

#### Scenario: Each game produces different base score distribution
- **WHEN** multiple games are started
- **THEN** the base score distributions across games are not identical (random variation)

#### Scenario: Base score sum constraint
- **WHEN** base scores are initialized
- **THEN** one_score + two_score + three_score + four_score + five_score + six_score == 60

#### Scenario: Base score minimum constraint
- **WHEN** base scores are initialized
- **THEN** each of one_score, two_score, three_score, four_score, five_score, six_score >= 5

#### Scenario: Base score maximum constraint
- **WHEN** base scores are initialized
- **THEN** each of one_score, two_score, three_score, four_score, five_score, six_score <= 15
