import dotenv from 'dotenv';

dotenv.config();

interface EnvConfig {
  PORT: number;
  NODE_ENV: string;
  MONGODB_URI: string;
  JWT_SECRET: string;
  JWT_EXPIRES_IN: string;
  FIREBASE_PROJECT_ID: string;
  FIREBASE_PRIVATE_KEY: string;
  FIREBASE_CLIENT_EMAIL: string;
  MAX_FILE_SIZE: number;
  UPLOAD_PATH: string;
  CORS_ORIGIN: string[];
  RATE_LIMIT_WINDOW_MS: number;
  RATE_LIMIT_MAX_REQUESTS: number;
}

const getEnvVariable = (key: string, defaultValue?: string): string => {
  const value = process.env[key] || defaultValue;
  if (!value) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
  return value;
};

export const env: EnvConfig = {
  PORT: parseInt(getEnvVariable('PORT', '5000'), 10),
  NODE_ENV: getEnvVariable('NODE_ENV', 'development'),
  MONGODB_URI: getEnvVariable('MONGODB_URI'),
  JWT_SECRET: getEnvVariable('JWT_SECRET'),
  JWT_EXPIRES_IN: getEnvVariable('JWT_EXPIRES_IN', '7d'),
  FIREBASE_PROJECT_ID: getEnvVariable('FIREBASE_PROJECT_ID'),
  FIREBASE_PRIVATE_KEY: getEnvVariable('FIREBASE_PRIVATE_KEY').replace(/\\n/g, '\n'),
  FIREBASE_CLIENT_EMAIL: getEnvVariable('FIREBASE_CLIENT_EMAIL'),
  MAX_FILE_SIZE: parseInt(getEnvVariable('MAX_FILE_SIZE', '5242880'), 10),
  UPLOAD_PATH: getEnvVariable('UPLOAD_PATH', './uploads'),
  CORS_ORIGIN: getEnvVariable('CORS_ORIGIN', 'http://localhost:3000').split(','),
  RATE_LIMIT_WINDOW_MS: parseInt(getEnvVariable('RATE_LIMIT_WINDOW_MS', '900000'), 10),
  RATE_LIMIT_MAX_REQUESTS: parseInt(getEnvVariable('RATE_LIMIT_MAX_REQUESTS', '100'), 10),
};
