import { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { productAPI, categoryAPI, cartAPI } from '../services/api';
import { useAuth } from '../context/AuthContext';

export default function Products() {
    const [products, setProducts] = useState([]);
    const [categories, setCategories] = useState([]);
    const [selectedCategory, setSelectedCategory] = useState(null);
    const [searchKeyword, setSearchKeyword] = useState('');
    const [loading, setLoading] = useState(true);
    const { user } = useAuth();

    useEffect(() => {
        fetchCategories();
        fetchProducts();
    }, [selectedCategory, searchKeyword]);

    const fetchCategories = async () => {
        try {
            const response = await categoryAPI.getAll();
            setCategories(response.data);
        } catch (error) {
            console.error('Error fetching categories:', error);
        }
    };

    const fetchProducts = async () => {
        try {
            setLoading(true);
            let response;
            if (searchKeyword) {
                response = await productAPI.search(searchKeyword, { page: 0, size: 20 });
            } else if (selectedCategory) {
                response = await productAPI.getByCategory(selectedCategory, { page: 0, size: 20 });
            } else {
                response = await productAPI.getAll({ page: 0, size: 20 });
            }
            setProducts(response.data.content || []);
        } catch (error) {
            console.error('Error fetching products:', error);
        } finally {
            setLoading(false);
        }
    };

    const addToCart = async (productId) => {
        if (!user) {
            alert('Please login to add items to cart');
            return;
        }
        try {
            await cartAPI.addItem({ productId, quantity: 1 });
            alert('Added to cart!');
        } catch (error) {
            alert('Error adding to cart');
        }
    };

    return (
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
            <h1 className="text-3xl font-bold text-gray-900 mb-8">Products</h1>

            <div className="mb-6 flex flex-wrap gap-4">
                <input
                    type="text"
                    placeholder="Search products..."
                    className="flex-1 min-w-[200px] px-4 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    value={searchKeyword}
                    onChange={(e) => setSearchKeyword(e.target.value)}
                />
                <select
                    className="px-4 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                    value={selectedCategory || ''}
                    onChange={(e) => setSelectedCategory(e.target.value || null)}
                >
                    <option value="">All Categories</option>
                    {categories.map((cat) => (
                        <option key={cat.id} value={cat.id}>{cat.name}</option>
                    ))}
                </select>
            </div>

            {loading ? (
                <div className="text-center py-12">Loading...</div>
            ) : (
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
                    {products.map((product) => (
                        <div key={product.id} className="bg-white rounded-lg shadow-md overflow-hidden hover:shadow-lg transition-shadow">
                            <div className="h-48 bg-gray-200 flex items-center justify-center">
                                {product.imageUrl ? (
                                    <img src={product.imageUrl} alt={product.name} className="h-full w-full object-cover" />
                                ) : (
                                    <span className="text-gray-400 text-4xl">📦</span>
                                )}
                            </div>
                            <div className="p-4">
                                <h3 className="text-lg font-semibold text-gray-900 mb-2">{product.name}</h3>
                                <p className="text-gray-600 text-sm mb-2 line-clamp-2">{product.description}</p>
                                <div className="flex items-center justify-between mt-4">
                                    <span className="text-2xl font-bold text-blue-600">${product.price}</span>
                                    <span className="text-sm text-gray-500">Stock: {product.stockQuantity}</span>
                                </div>
                                <div className="mt-4 flex gap-2">
                                    <Link
                                        to={`/products/${product.id}`}
                                        className="flex-1 bg-gray-200 hover:bg-gray-300 text-gray-800 px-4 py-2 rounded-md text-center text-sm font-medium"
                                    >
                                        View
                                    </Link>
                                    <button
                                        onClick={() => addToCart(product.id)}
                                        disabled={product.stockQuantity === 0}
                                        className="flex-1 bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md text-sm font-medium disabled:bg-gray-400"
                                    >
                                        Add to Cart
                                    </button>
                                </div>
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
}
