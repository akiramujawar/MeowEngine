//
// Created by Akira Mujawar on 24/09/26.
//

#ifndef MEOWENGINE_UNORDEREDMAP_HPP
#define MEOWENGINE_UNORDEREDMAP_HPP
#include <vector>

namespace MeowEngine {
    class UnorderedMap {};

    // command
    class Command {
    public:
        virtual ~Command() {}
        virtual void Exectue() {}
    };

    // flyweight
    class TreeModal{};
    class Tree {
        TreeModal* tree;
        int height;
        int width;
    };

    // observer
    class Event {};
    class Observer {
    public:
        virtual ~Observer() {}
        virtual void OnNotify(Event event) {}
    };
    class AcehievementObserver : public Observer {
    public:
        virtual void OnNotify(Event event) override{}
    };

    class Subject {
        void AddObserver(Observer* observer);
        void RemoveObserver(Observer* observer);
        void NotifyObserver(Event event);

        std::vector<Observer*> observers;
    };

    // state
    class State {
        void OnStart();
        void OnUpdate();
        void OnEnd();

    private:
        State* NextState;
        State* PreviousState;
    };


}

#endif //MEOWENGINE_UNORDEREDMAP_HPP