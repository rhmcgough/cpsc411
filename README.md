# CPSC 411 Semester Project

This is a semester project for CPSC411 Mobile App Development at California State Univerity Fullerton. Our project is a Recipe app built using SwiftUI that uses TheMealDB. View full recipes with ingredients and instructions, save favorites to a personal account, and filter by category. 

## Features
- Home: Featured recipes and categories
- Search: Search by name, popular search suggestions, and category filters
- Recipe details: Tap any recipe for a detail sheet with category, ingredients, and instructions
- Favorites: Save recipes to return to later with the heart button. Remove with the trash button or swipe-to-delete
- Create: Add your own recipes with a photo, description, prep/cook time, servings, ingredients and instructions. View them in saved recipes. 
- Light and Dark Mode with a shared color theme

## Setup
1. Clone this repository 
2. Open `Navigation Basics.xcodeproj` in XCode using the iOS 26.5 SDK or later. 
3. Select an iOS 26.5+ simulator or device
4. Build and run using cmd+R.
5. Create an account under the settings tab to use favorites and create. 

## API
TheMealDB provides a free tier for their API for testing and personal projects. The API key is public, so no secret keys are kept in this repository. 

| Endpoint | Purpose |
| - | - | 
| `search.php?s=` | Home recipes and SearchView |
| `filter.php?c=` | Catgeory filters |
| `lookup.php?i=` | Full recipe in the detail sheet |

## Persistence
All data is stored locally with `UserDefaults` directly using `@AppStorage`. No database is used, database design is not in the scopee of CPSC411 or this project.

| | |
| - |  - |
| Registered Accounts | `usersData` |
| Logged in User | `currentUsername`, `isLoggedIn`| 
| Favorites | `favoriteRecipes_<username>` |
| Created recipes | `createdRecipes_<username>` |

## Summary of Requirements:
This section outlined how our projects fulfills the requirements set in the [project outline](https://drive.google.com/file/d/1ygVFZsbv3fsJVS1zV-4GAQ6bxSk9PXS4/view).

### SwiftUI Application Structure and Navigation
- Screens: Home, Search, Create, Favorites, Account, RecipeDetailSheet, CreatedRecipeDetail
- Navigation: `TabView`, `NavigationStack`, `.sheet` (API Recipe Details), `NavigationLink` (created recipe details), overelay (success screen)
- Dynamic Content: recipes load live from TheMealDB, Favorites and MyRecipes show the logged in user's data. 

### Swift Data Structures and Types
- Array: recipe lists, categories, ingredient lists
- Struct: `TheMealDB.Meal`, `TheMealDB.MealDetail`, `Recipe`, `UserAccount`
- Class: `TheMealDB` shared API service, `Created Recipes` for stored user recipes.
- Optional: missing API fields (`strCategory`, `strMealThumb`), recipe photos (`imageData`), loading results and error messages. 
- Dictionary: ffull recipe JSON decodded as `[String: String]` in `MealDetail.fields`
- Tuple: `(name, measure)` ingredient pairs. 

### WebAPI Integration
- Uses TheMealDB's free public API. No API key required
- Uses endpoints `search.php` (to search by name), `filter.php` (to search by filter), and `lookup.php` to fetch the full recipe.
- Loading and Error states on Home and with retry on Search and RecipeDetailSheet (`LoadingView`)

#### SwiftUI Elements and User Interaction
- Uses List, Form, TextField, SecureField, TextEditor, PhotosPicker, Menu, Alert, Button, ScrollView, LazyVGrid, AsyncImage, ContentUnavailableView, sheets
- User input changes app data and state: search, category filters, login/registration, favorites, recipe creation and deletion

### Persistent Data and User Data
- Accounts, favorites and created recipes are saved in UserDefaults and remain after relaunching the app 
- Each user has their own favorites and created recipes. Users can add and delete both favorites and created recipes

### Animation, Appearance, and Usability
- Animated success screen after creating a recipe
- Light and Dark Mode colors defined once in Theme.swift and used on every screen

### Version Control and Documentation
- GitHub repository with commits from all team members
- This README

## Demos
- To be implemented

## Contributors 
- [Ryan McGough](https://github.com/rhmcgough)
- [Melissa Chen](https://github.com/melissaachen)
