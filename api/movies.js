const categoryPaths = {
  popular: 'movie/popular',
  nowPlaying: 'movie/now_playing',
  topRated: 'movie/top_rated',
  upcoming: 'movie/upcoming',
};

module.exports = async function handler(req, res) {
  if (req.method !== 'GET') {
    res.setHeader('Allow', 'GET');
    return res.status(405).json({ error: 'Method not allowed.' });
  }

  const category = typeof req.query.category === 'string'
    ? req.query.category
    : '';
  const query = typeof req.query.query === 'string'
    ? req.query.query.trim()
    : '';
  const hasCategory = Object.prototype.hasOwnProperty.call(
    req.query,
    'category',
  );
  const hasQuery = Object.prototype.hasOwnProperty.call(req.query, 'query');

  if (hasCategory === hasQuery) {
    return res.status(400).json({ error: 'Provide one category or query.' });
  }

  let path;
  const params = new URLSearchParams({ language: 'id-ID', page: '1' });
  if (hasCategory) {
    path = categoryPaths[category];
    if (!path) {
      return res.status(400).json({ error: 'Unknown movie category.' });
    }
  } else {
    if (!query || query.length > 100) {
      return res.status(400).json({ error: 'Invalid search query.' });
    }
    path = 'search/movie';
    params.set('query', query);
    params.set('include_adult', 'false');
  }

  const token = process.env.TMDB_READ_ACCESS_TOKEN;
  if (!token) {
    return res.status(500).json({ error: 'TMDB access token is not configured.' });
  }

  try {
    const response = await fetch(
      `https://api.themoviedb.org/3/${path}?${params.toString()}`,
      {
        headers: {
          Authorization: `Bearer ${token}`,
          accept: 'application/json',
        },
      },
    );
    const body = await response.json();
    return res.status(response.status).json(body);
  } catch (error) {
    console.error('TMDB request failed:', error);
    return res.status(502).json({ error: 'TMDB request failed.' });
  }
};
