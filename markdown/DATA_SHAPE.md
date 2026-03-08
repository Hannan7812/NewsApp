### Data stored

The main data being stored is of two types: User Data and News Articles.

### News Articles
News articles include:
- Article ID: A unique identifier for each article (e.g., UUID).
- Headline: A string representing the title of the article.
- Content: A string containing the full text of the article.
- ImageURL: A string representing the URL of the article's associated image.
- Publication Date: A timestamp indicating when the article was published.
- Author: A string representing the name of the article's author.
- Source: A string indicating the source or publisher of the article.
- Insights: An object containing:
  - Political Leaning: A string indicating the political bias of the article "Left", "Neutral", "Right".
  - Sentiment: A string indicating the sentiment of the article "Optimistic", "Neutral", "Pessimistic".
  - Key Named Entities: An array of strings representing important entities mentioned in the article (e.g., people, organizations, locations).
  - Summary: A string providing a brief summary of the article's content.
  - Outlet History: A string summarizing the historical bias of the news outlet.

#### User Data
User data includes:
- User ID: A unique identifier for each user (e.g., UUID).
- Username: A string representing the user's chosen name.
- Email: A string containing the user's email address.
- Password Hash: A string representing the hashed password for security.
- Profile preferences: An object containing user preferences for:
  - Preferred News Categories: An array of strings indicating the user's favorite news categories (e.g., "Technology", "Health", "Sports").
  - View political leaning insight: A boolean indicating whether the user wants to see political leaning insights.
  - View sentiment insight: A boolean indicating whether the user wants to see sentiment insights.
  - View Summary insight: A boolean indicating whether the user wants to see article summaries.
  - Political lean preference: A string indicating the user's preferred political leaning for news articles ("Left", "Neutral", "Right", "No Preference").
  - Sentiment preference: A string indicating the user's preferred sentiment for news articles ("Optimistic", "Neutral", "Pessimistic", "No Preference").