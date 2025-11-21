import { useState, useEffect } from 'react';
import { orderAPI } from '../services/api';

export default function Orders() {
    const [orders, setOrders] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchOrders();
    }, []);

    const fetchOrders = async () => {
        try {
            const response = await orderAPI.getUserOrders({ page: 0, size: 20 });
            setOrders(response.data.content || []);
        } catch (error) {
            console.error('Error fetching orders:', error);
        } finally {
            setLoading(false);
        }
    };

    if (loading) return <div className="text-center py-12">Loading...</div>;

    return (
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
            <h1 className="text-3xl font-bold text-gray-900 mb-8">My Orders</h1>

            {orders.length === 0 ? (
                <div className="text-center py-12">
                    <p className="text-gray-600 text-lg">No orders yet</p>
                </div>
            ) : (
                <div className="space-y-4">
                    {orders.map((order) => (
                        <div key={order.id} className="bg-white rounded-lg shadow p-6">
                            <div className="flex justify-between items-start mb-4">
                                <div>
                                    <h3 className="text-lg font-semibold">Order #{order.id}</h3>
                                    <p className="text-gray-600 text-sm">
                                        {new Date(order.createdAt).toLocaleDateString()}
                                    </p>
                                </div>
                                <span className={`px-3 py-1 rounded-full text-sm font-medium ${order.status === 'DELIVERED' ? 'bg-green-100 text-green-800' :
                                        order.status === 'PROCESSING' ? 'bg-blue-100 text-blue-800' :
                                            order.status === 'SHIPPED' ? 'bg-purple-100 text-purple-800' :
                                                'bg-gray-100 text-gray-800'
                                    }`}>
                                    {order.status}
                                </span>
                            </div>
                            <div className="border-t pt-4">
                                <p className="text-gray-700 mb-2">
                                    <strong>Shipping Address:</strong> {order.shippingAddress}
                                </p>
                                <p className="text-gray-700 mb-4">
                                    <strong>Items:</strong> {order.orderItems?.length || 0}
                                </p>
                                <p className="text-xl font-bold text-blue-600">
                                    Total: ${order.totalAmount}
                                </p>
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
}
