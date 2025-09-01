import React, { useState, useEffect, useCallback } from 'react';
import './App.css';

const GAME_DURATION = 60;
const TARGET_TYPES = ['alien', 'bat', 'tiara'];

const sarcasticMessages = {
  hit: [
    "Oh wow, you actually hit something. Shocking.",
    "Look at you go, hotshot. Don't let it go to your head.",
    "Finally! I was starting to think you were blindfolded.",
    "Well, well. Even a broken clock is right twice a day.",
    "Amazing! You found the targets. They're only GIANT and GLOWING.",
    "Congratulations! You did the bare minimum!",
    "One more hit like that and you might almost be average.",
    "Miracle! The universe has aligned in your favor... briefly.",
    "Oh, so you DO know how to click things. Fascinating.",
    "I'd applaud but I don't have hands. Just wings. Deal with it.",
    "That was almost impressive. ALMOST.",
    "Don't get cocky, champ. That was probably just luck.",
    "Wow, your aim improved from 'terrible' to 'merely bad'!",
    "I'm as surprised as you are that you hit that.",
    "Quick! Someone alert the press! They actually scored!",
    "Was that skill or did you just sneeze at the right moment?",
    "Progress! You're slowly evolving from hopeless to pathetic.",
    "I've seen houseplants with better reflexes, but sure.",
    "That hit was so unexpected, I nearly choked on my feathers.",
    "Bravo! You've mastered the complex art of... pointing and clicking."
  ],
  miss: [
    "Really? You missed THAT? It was right there!",
    "I've seen toddlers with better hand-eye coordination.",
    "The target was the size of a barn and somehow you missed.",
    "Did you close your eyes? Be honest.",
    "That's not how you're supposed to play... but okay.",
    "Are you even trying? Because it doesn't look like it.",
    "The empty space thanks you for the attention.",
    "Congratulations! You've invented a new way to fail!",
    "I'm beginning to think you're doing this on purpose.",
    "The target was RIGHT THERE. Like, literally right there.",
    "Are you playing with your feet? That would explain things.",
    "This is painful to watch. And I'm a bird.",
    "I've lost count of your misses. My brain refuses to process this.",
    "At this point I'm impressed by your consistency... in failing.",
    "Did the target offend you personally? Why won't you hit it?",
    "The void called. It wants its clicks back.",
    "I'm starting a support group for neglected targets.",
    "Your aim is so bad, it's becoming performance art.",
    "Fun fact: You've missed so many times, it's statistically impossible.",
    "I'm reconsidering my life choices as a game narrator.",
    "That miss was so bad, even the aliens felt sorry for you.",
    "You know what? The targets are probably scared of you... in reverse.",
    "My faith in humanity drops with every miss. Thanks for that.",
    "Are you sure you're using the right end of your finger?",
    "Plot twist: The real target was confidence, and you missed that too."
  ],
  gameEnd: [
    "Well, that was... something. I guess.",
    "You tried. That's what matters, right? Right?",
    "I've seen worse. Not much worse, but worse.",
    "Your performance was as expected. Low expectations, but still.",
    "At least you showed up. That counts for something.",
    "Don't quit your day job. Seriously. Don't.",
    "That was certainly... an attempt at playing a game.",
    "I've watched paint dry with more excitement than that.",
    "Your score reflects your natural talent... perfectly.",
    "Time's up! Thank goodness, I was running out of sarcasm.",
    "And that's a wrap on whatever that was supposed to be.",
    "I'd say 'better luck next time' but we both know that's not happening.",
    "Your gaming skills are truly... unique. Let's go with that.",
    "Well, you definitely played a game. Sort of. Technically.",
    "I'll remember this performance... unfortunately.",
    "That was 60 seconds of my life I'll never get back.",
    "Your dedication to mediocrity is truly inspiring.",
    "I've seen more action in a chess tournament.",
    "Final score achieved! And by 'achieved' I mean 'barely managed'.",
    "Time to update your résumé with 'Professional Target Misser'.",
    "That was an adventure... if adventures were incredibly boring.",
    "Thanks for playing! My therapist will hear about this.",
    "Game over! Now I need to go lie down and question everything.",
    "Your performance was so memorable, I'm already forgetting it."
  ],
  zeroScore: [
    "Zero points? ZERO?! I'm genuinely impressed by how bad that was.",
    "Congratulations! You've achieved the impossible - negative skill!",
    "I didn't know it was possible to be THIS bad at clicking things.",
    "You know the targets were supposed to be HIT, right?",
    "Well, at least you're consistent. Consistently terrible.",
    "Zero? That's not even a participation trophy level!",
    "I'm speechless. And I'm NEVER speechless. Look what you did.",
    "You've broken the laws of probability. And my spirit.",
    "This is why aliens don't visit Earth anymore.",
    "I've seen rocks with better gaming skills than this.",
    "Zero points is actually an achievement... in being terrible.",
    "My grandmother could've scored higher, and she's been dead for 50 years.",
    "You've made history! As the worst player I've ever seen.",
    "This performance will haunt my nightmares forever.",
    "I need therapy after watching that train wreck.",
    "You've created a new category: 'Aggressively Bad at Games'.",
    "That wasn't gaming, that was abstract art. Very abstract.",
    "I question every life choice that led me to witness this.",
    "You've somehow made losing look like a competitive sport."
  ]
};

function Target({ type, x, y, onHit, id }) {
  const renderTarget = () => {
    if (type === 'alien') {
      return '👽';
    } else if (type === 'bat') {
      return '🦇';
    } else if (type === 'tiara') {
      return '👑';
    }
    return '?';
  };

  return (
    <div
      className={`target target-${type}`}
      style={{ left: `${x}%`, top: `${y}%` }}
      onClick={(event) => onHit(id, event)}
    >
      {renderTarget()}
    </div>
  );
}

function App() {
  const [gameState, setGameState] = useState('ready'); // ready, playing, ended
  const [score, setScore] = useState(0);
  const [timeLeft, setTimeLeft] = useState(GAME_DURATION);
  const [targets, setTargets] = useState([]);
  const [message, setMessage] = useState('');
  const [messageKey, setMessageKey] = useState(0);
  const [nextTargetId, setNextTargetId] = useState(0);

  const getRandomMessage = (category) => {
    const messages = sarcasticMessages[category];
    return messages[Math.floor(Math.random() * messages.length)];
  };

  const spawnTarget = useCallback(() => {
    const type = TARGET_TYPES[Math.floor(Math.random() * TARGET_TYPES.length)];
    const x = Math.random() * 85; // Leave some margin
    const y = 20 + Math.random() * 65; // Start below ostrich chat area
    
    const newTarget = {
      id: nextTargetId,
      type,
      x,
      y,
      timestamp: Date.now()
    };
    
    setTargets(prev => [...prev, newTarget]);
    setNextTargetId(prev => prev + 1);
    
    // Remove target after 2-4 seconds if not hit
    setTimeout(() => {
      setTargets(prev => prev.filter(t => t.id !== newTarget.id));
    }, 2000 + Math.random() * 2000);
  }, [nextTargetId]);

  const handleTargetHit = (targetId, event) => {
    event.stopPropagation(); // Prevent miss handler from firing
    setTargets(prev => prev.filter(t => t.id !== targetId));
    setScore(prev => prev + 10);
    setMessage(getRandomMessage('hit'));
    setMessageKey(prev => prev + 1);
  };

  const handleMiss = (event) => {
    // Only trigger miss if clicking on empty space during gameplay
    if (gameState === 'playing' && 
        !event.target.closest('.target') && 
        !event.target.closest('.hud') &&
        !event.target.closest('.floating-ostrich-container') &&
        !event.target.closest('.menu')) {
      setMessage(getRandomMessage('miss'));
      setMessageKey(prev => prev + 1);
    }
  };

  const startGame = () => {
    setGameState('playing');
    setScore(0);
    setTimeLeft(GAME_DURATION);
    setTargets([]);
    setMessage('');
    setNextTargetId(0);
  };

  const endGame = useCallback(() => {
    setGameState('ended');
    setTargets([]);
    if (score > 0) {
      setMessage(getRandomMessage('gameEnd'));
    } else {
      setMessage(getRandomMessage('zeroScore'));
    }
  }, [score]);

  // Game timer
  useEffect(() => {
    if (gameState === 'playing' && timeLeft > 0) {
      const timer = setTimeout(() => {
        setTimeLeft(prev => prev - 1);
      }, 1000);
      return () => clearTimeout(timer);
    } else if (gameState === 'playing' && timeLeft === 0) {
      endGame();
    }
  }, [gameState, timeLeft, endGame]);

  // Target spawning
  useEffect(() => {
    if (gameState === 'playing') {
      const spawnInterval = setInterval(() => {
        spawnTarget();
      }, 800 + Math.random() * 1200); // Spawn every 0.8-2 seconds
      
      return () => clearInterval(spawnInterval);
    }
  }, [gameState, spawnTarget]);

  return (
    <div className="app" onClick={handleMiss}>
      <div className="stars"></div>
      <div className="stars2"></div>
      <div className="stars3"></div>
      
      <div className="game-container">
        <div className="hud">
          <div className="score">Score: {score}</div>
          <div className="timer">{gameState === 'playing' ? `Time: ${timeLeft}s` : ''}</div>
        </div>

        {gameState === 'ready' && (
          <div className="menu">
            <h1 className="title">🛸 ALIEN HUNTER 🛸</h1>
            <p className="instructions">
              Tap the aliens 👽, bats 🦇, and tiaras 👑 to score points!<br/>
              You have 60 seconds to become the ultimate space hunter!
            </p>
            <button className="start-button" onClick={startGame}>
              START HUNTING
            </button>
          </div>
        )}

        {gameState === 'playing' && (
          <div className="game-area">
            {targets.map(target => (
              <Target
                key={target.id}
                id={target.id}
                type={target.type}
                x={target.x}
                y={target.y}
                onHit={handleTargetHit}
              />
            ))}
          </div>
        )}

        {gameState === 'ended' && (
          <div className="menu">
            <h1 className="title">🌌 MISSION COMPLETE 🌌</h1>
            <div className="final-score">Final Score: {score}</div>
            <p className="end-message">{message}</p>
            <button className="start-button" onClick={startGame}>
              HUNT AGAIN
            </button>
          </div>
        )}

        {message && gameState === 'playing' && (
          <div className="floating-ostrich-container">
            <div className="floating-ostrich" key={messageKey}>
              <img src="/ostrich.png" alt="ostrich" className="ostrich-img-small" />
            </div>
            <div className="ostrich-message" key={`msg-${messageKey}`}>
              {message}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default App;