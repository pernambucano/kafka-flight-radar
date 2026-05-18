FROM ruby:3.2-slim
WORKDIR /app
COPY Gemfile ./
RUN bundle install
COPY . .
CMD ["ruby", "map_consumer.rb"]
