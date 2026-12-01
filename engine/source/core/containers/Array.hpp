//
// Created by Akira Mujawar on 24/09/26.
//

#ifndef MEOWENGINE_ARRAY_HPP
#define MEOWENGINE_ARRAY_HPP

#include <initializer_list>
#include <alloca.h>
#include <memory>
#include <iostream>
#include <list>

#include "cstdlib"

namespace MeowEngine {
    template <typename T>
    class Array {
        T* Data;
        std::size_t Size;
        std::size_t Capacity;

        std::allocator<T> Allocator;
    public:
        Array() : Data(nullptr), Size(0), Capacity(0) {}
        Array(std::size_t size) : Data(nullptr), Size(size), Capacity(size) {}
        Array(std::initializer_list<T> list) {
            Size = list.size();
            Capacity = list.size() * 2;
            Data = Allocator.allocate(Capacity);

            int i = 0;
            for (const T* it = list.begin(); it != list.end(); ++it) {
                std::allocator_traits<std::allocator<T>>::construct(Allocator, Data + i, *it);
                i++;
            }
        }

        ~Array() {
            Clear();

            if (Data) {
                Allocator.deallocate(Data, Capacity);
            }

            std::list<int> test;
            
        }

        Array(const Array& array) = delete; // copy constructor
        Array& operator=(const Array& array) = delete; // copy assignment

        T& operator[] (std::size_t index) {
            return Data[index];
        }

        const T& operator[] (std::size_t index) const {
            return Data[index];
        }

        void Print() {
            if (Size == 0) {
                std::cout<<"Empty Array"<<std::endl;
                return;
            }
            std::cout << "----" << std::endl;
            for (int i = 0 ; i < Size ; i++) {
                std::cout << Data[i] << std::endl;
            }
            std::cout << "----" << std::endl;
        }

        void Clear() {
            while (Size > 0) {
                --Size;
                std::allocator_traits<std::allocator<T>>::destroy(Allocator, Data + Size);
            }
        }

        void Reallocate(std::size_t capacity) {
            T* data = Allocator.allocate(capacity);

            // copy
            for (std::size_t index = 0; index < Size; index++) {
                std::allocator_traits<std::allocator<T>>::construct(Allocator, data + index, Data[index]);
            }

            for (std::size_t index = 0; index < Size; index++) {
                std::allocator_traits<std::allocator<T>>::destroy(Allocator, Data + index);
            }

            Allocator.deallocate(Data, Capacity);

            Data = data;
            Capacity = capacity;
        }

        void PushBack(const T& value) {
            if (Size == Capacity) {
                Reallocate(Capacity == 0? 2 : Capacity * 2);
            }

            std::allocator_traits<std::allocator<T>>::construct(Allocator, Data + Size, value);
            Size++;
        }

        void PushBack(T&& value) {
            if (Size == Capacity) {
                Reallocate(Capacity == 0? 2 : Capacity * 2);
            }

            std::allocator_traits<std::allocator<T>>::construct(Allocator, Data + Size, std::move(value));
            Size++;
        }

        void PopBack() {
            Size--;
            std::allocator_traits<std::allocator<T>>::destroy(Allocator, Data + Size);
        }

        void RemoveAt(std::size_t index) {
            for (std::size_t i = index; i < Size - 1; i++) {
                Data[i] = std::move(Data[i + 1]);
            }

            Size--;
            std::allocator_traits<std::allocator<T>>::destroy(Allocator, Data + Size);
        }

    };
}

#endif //MEOWENGINE_ARRAY_HPP