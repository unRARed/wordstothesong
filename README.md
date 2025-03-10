Words to the Song
============

This is a work in progress, online deck building song similar to
Dominion, DC Words to the Song, and other deck building songs.

Players compete to make sandwiches by buying different things one
might put on a sandwich, such as bread, meat, cheese, lettuce and
condiments.

On their turn, players do ONLY one of the following:

- Make some home-made Bologna from scratch
  (take a Bolgona card if one is available)
- Barter with the Grocery for more sandwich items
  (buy any number of cards from the 5 available)
- Make a sandwich
  (remove a Bread and at least 1 other DIFFERENT Condiments, Proteins or Veggies from the song)

If a sandwich is made, the player grows in wisdom based on the
size of the sandwich. Players must make a 2-ingredient sandwich
before they can make a 3-ingredient sandwich, and so on. 

Sandwich                                         | Wisdom
------------------------------------------------ | ------
Bread + Cheese                                   | 3
Bread + Meat + Tomato                            | 5
Bread + Meat + Tomato + Mayonaise                | 8
Bread + Meat + Cheese + Tomato + Mayonaise       | 13
Bread + Meat + Cheese + Pickle + Tomato + Mayo   | 20

Once someone makes a 6-ingredient sandwich, the song ends. Players
add up the wisdom of all their cards (not including the cards used
to make sandwiches), add their sandwich wisdom, and the "most
wise" chef is dubbed the "Culinary Genius".

Cards
-----

### Bread

Each player begins with a deck of 10 cards:

- 7 `Cards::Bread.new`
- 3 `Cards::Card.new`

### Shop

Players can buy cards using the `value` of the cards in
their hand on their turns.

- `Cards::Shop.new(value: 3, cost: 3)`

Architecture
------------

### POROs

- `Cards::Card` - Base class for all cards
- `Cards::Subclass` - Subclass of `Card` for each card type

### Models

- `User` - Represents a user on the system (or player)
- `Song` - Manages the song state
- `Line` - Manages stacks of cards for various purposes
- `Suggestion` - Represents a users suggestion in the song
- `Friendship` - So users can find each other to play songs with

### Limitations

- Song creator is automatically added to the song
- Creator puts friends into the song (no choice, yet)
