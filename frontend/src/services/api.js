import axios from 'axios';

const API_BASE_URL = 'http://localhost:8080/api';

const api = axios.create({
    baseURL: API_BASE_URL,
    headers: {
        'Content-Type': 'application/json',
    },
});

// Add token to requests
api.interceptors.request.use((config) => {
    const token = localStorage.getItem('token');
    if (token) {
        config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
});

// Auth API
export const authAPI = {
    register: (data) => api.post('/auth/register', data),
    login: (data) => api.post('/auth/login', data),
};

// Product API
export const productAPI = {
    getAll: (params) => api.get('/products', { params }),
    getById: (id) => api.get(`/products/${id}`),
    search: (keyword, params) => api.get('/products/search', { params: { keyword, ...params } }),
    getByCategory: (categoryId, params) => api.get(`/products/category/${categoryId}`, { params }),
    create: (data) => api.post('/products', data),
    update: (id, data) => api.put(`/products/${id}`, data),
    delete: (id) => api.delete(`/products/${id}`),
};

// Category API
export const categoryAPI = {
    getAll: () => api.get('/categories'),
    getById: (id) => api.get(`/categories/${id}`),
    create: (data) => api.post('/categories', data),
    update: (id, data) => api.put(`/categories/${id}`, data),
    delete: (id) => api.delete(`/categories/${id}`),
};

// Cart API
export const cartAPI = {
    getItems: () => api.get('/cart'),
    addItem: (data) => api.post('/cart', data),
    updateItem: (id, quantity) => api.put(`/cart/${id}`, null, { params: { quantity } }),
    removeItem: (id) => api.delete(`/cart/${id}`),
    clear: () => api.delete('/cart'),
};

// Order API
export const orderAPI = {
    checkout: (data) => api.post('/orders/checkout', data),
    getUserOrders: (params) => api.get('/orders', { params }),
    getById: (id) => api.get(`/orders/${id}`),
    getAllOrders: (params) => api.get('/orders/admin/all', { params }),
    updateStatus: (id, status) => api.patch(`/orders/admin/${id}/status`, null, { params: { status } }),
};

export default api;
