import { Link } from 'react-router-dom';

export default function Home() {
    return (
        <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16">
                <div className="text-center">
                    <h1 className="text-5xl font-extrabold text-gray-900 sm:text-6xl md:text-7xl">
                        Welcome to <span className="text-blue-600">E-Shop</span>
                    </h1>
                    <p className="mt-6 text-xl text-gray-600 max-w-3xl mx-auto">
                        Your one-stop destination for all your shopping needs. Discover amazing products at great prices.
                    </p>
                    <div className="mt-10 flex justify-center gap-4">
                        <Link
                            to="/products"
                            className="px-8 py-3 border border-transparent text-base font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700 md:py-4 md:text-lg md:px-10"
                        >
                            Shop Now
                        </Link>
                        <Link
                            to="/register"
                            className="px-8 py-3 border border-transparent text-base font-medium rounded-md text-blue-600 bg-white hover:bg-gray-50 md:py-4 md:text-lg md:px-10"
                        >
                            Get Started
                        </Link>
                    </div>
                </div>

                <div className="mt-20 grid grid-cols-1 gap-8 sm:grid-cols-2 lg:grid-cols-3">
                    <div className="bg-white rounded-lg shadow-lg p-6">
                        <div className="text-blue-600 text-4xl mb-4">🚚</div>
                        <h3 className="text-xl font-semibold text-gray-900 mb-2">Fast Delivery</h3>
                        <p className="text-gray-600">Get your orders delivered quickly and safely to your doorstep.</p>
                    </div>
                    <div className="bg-white rounded-lg shadow-lg p-6">
                        <div className="text-blue-600 text-4xl mb-4">💳</div>
                        <h3 className="text-xl font-semibold text-gray-900 mb-2">Secure Payment</h3>
                        <p className="text-gray-600">Shop with confidence using our secure payment system.</p>
                    </div>
                    <div className="bg-white rounded-lg shadow-lg p-6">
                        <div className="text-blue-600 text-4xl mb-4">⭐</div>
                        <h3 className="text-xl font-semibold text-gray-900 mb-2">Quality Products</h3>
                        <p className="text-gray-600">We offer only the best quality products for our customers.</p>
                    </div>
                </div>
            </div>
        </div>
    );
}
